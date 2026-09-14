"""Fit the free numbers of alignment.py so that its ties hold: at each tie, our
reference track runs along the named OSM way and ends exactly on its node.

- a start tie sets the alignment's start point and bearing directly;
- an end tie on a diverging alignment solves the divergence chainage and the
  arc so the final tangent is collinear with the way, then sets the tangent
  length to land on the node.
Rewrites alignment.py in place. Run, then export_geojson.py, then test_alignment.py."""
import json, math, re, copy
import geometry as G
import osmdata
from alignment import alignments, track_spacing
from export_geojson import to_xy, to_lonlat, offsets   # noqa: E402  (importing runs the export once)

def way_direction_at(way_id, node, travel_bearing, which):
    """bearing of the way segment our tangent overlaps at `node`: for a start tie the
    segment we leave along, for an end tie the segment we arrive along (the way may
    kink at the node); oriented within 90° of travel_bearing"""
    pts = osmdata.way_nodes(way_id); i = osmdata.node_index(way_id, node)
    brg = osmdata.segment_bearing(to_xy, pts[i], pts[i + 1]) if i + 1 < len(pts) else osmdata.segment_bearing(to_xy, pts[i - 1], pts[i])
    forward = abs((brg - travel_bearing + 180) % 360 - 180) <= 90   # does the way run our way?
    # our tangent overlaps the segment behind the node (end tie) or ahead of it (start tie),
    # "behind/ahead" in our travel direction
    want_ahead = (which == "start")
    use_next = (want_ahead == forward)
    if use_next and i + 1 < len(pts): a, b = pts[i], pts[i + 1]
    elif not use_next and i > 0: a, b = pts[i - 1], pts[i]
    else: a, b = (pts[i], pts[i + 1]) if i + 1 < len(pts) else (pts[i - 1], pts[i])
    brg = osmdata.segment_bearing(to_xy, a, b)
    return brg if abs((brg - travel_bearing + 180) % 360 - 180) <= 90 else (brg + 180) % 360

def reference(tie):
    """the tie's track that carries a node: {track, way, node}"""
    for n, t in tie["tracks"].items():
        if "node" in t: return {"track": n, **t}
    raise ValueError("a tie needs one track with a node")

def track_offset(alignment, track):
    a = alignments[alignment]
    if "diverges_from" not in a: return offsets(a["tracks"])[track - 1]
    div = a["diverges_from"]; parent = alignments[div["alignment"]]
    outer = (parent["tracks"] - 1) / 2 * track_spacing
    side = -1 if div["side"] == "east" else 1
    d = side * (outer + (track - parent["tracks"]) * track_spacing)
    return -d if div.get("reverse") else d

src = open("alignment.py").read()

# --- start ties: put the reference track on the node, alignment bearing along the way
for name, a in alignments.items():
    tie = a.get("ties", {}).get("start")
    if not tie: continue
    tie = reference(tie)
    brg = way_direction_at(tie["way"], tie["node"], a["bearing"], "start")
    d = track_offset(name, tie["track"])          # track = centreline offset by d to the left
    theta = math.radians(90 - brg)
    nx, ny = to_xy(*tie["node"])
    cx, cy = nx + d * math.sin(theta), ny - d * math.cos(theta)   # centreline = track shifted right by d
    lon, lat = to_lonlat(cx, cy)
    src = re.sub(r'("start": \[)[-\d.]+, [-\d.]+(\])', rf'\g<1>{lon:.7f}, {lat:.7f}\2', src, count=1)
    src = re.sub(r'"bearing": [\d.]+,', f'"bearing": {brg:.4f},', src, count=1)
    a["start"] = [lon, lat]; a["bearing"] = brg
    print(f"{name} start: track {tie['track']} on way {tie['way']} node, bearing {brg:.4f}°")

# --- the station: the band centred over the combined corridor, on straight track ------------
def newton2(err, vals, steps, bounds, label):
    for it in range(40):
        e0 = err(vals); J = []
        for k in range(2):
            v2 = list(vals); v2[k] += steps[k]; e = err(v2); J.append([(e[0]-e0[0])/steps[k], (e[1]-e0[1])/steps[k]])
        det = J[0][0]*J[1][1] - J[0][1]*J[1][0]
        if abs(det) < 1e-14: break
        d0 = (-e0[0]*J[1][1] + e0[1]*J[1][0]) / det; d1 = (-J[0][0]*e0[1] + J[0][1]*e0[0]) / det
        damp = max(1.0, abs(d0) / (20*steps[0]), abs(d1) / (20*steps[1]))
        vals = [max(bounds[k][0], min(bounds[k][1], vals[k] + [d0, d1][k] / damp)) for k in range(2)]
        if abs(e0[0]) < 1e-7 and abs(e0[1]) < 1e-5: break
    e = err(vals); print(f"{label}: {[round(v, 3) for v in vals]} -> residual {e[0]:.2e}, {e[1]:.2e}"); return vals

def way_segments(way_id):
    pts = [to_xy(*p) for p in osmdata.way_nodes(way_id)]; return list(zip(pts, pts[1:]))

def nearest_on(segs, x, y):
    """(point, bearing) of the nearest point on the segments"""
    best = (1e18, None, None)
    for a, b in segs:
        dx, dy = b[0]-a[0], b[1]-a[1]; L = math.hypot(dx, dy)
        t = max(0, min(1, ((x-a[0])*dx + (y-a[1])*dy) / (L*L))); q = (a[0]+t*dx, a[1]+t*dy); d = math.dist((x, y), q)
        if d < best[0]: best = (d, q, math.degrees(math.atan2(dx, dy)) % 360)
    return best[1], best[2]

def lateral(x, y, brg, q):
    theta = math.radians(90 - brg); ux, uy = math.cos(theta), math.sin(theta)
    return -(q[0]-x)*uy + (q[1]-y)*ux      # > 0: q is to our left

# --- end ties on diverging alignments: solve (divergence chainage, arc), then the tangent length
def fit_end_ties():
  global src
  for name, a in alignments.items():
      tie = a.get("ties", {}).get("end")
      if not tie or "diverges_from" not in a: continue
      tie = reference(tie)
      div = a["diverges_from"]; parent = alignments[div["alignment"]]
      ppts = G.trace(to_xy(*parent["start"]), parent["bearing"], parent["elements"])
      d = track_offset(name, tie["track"])
      nx, ny = to_xy(*tie["node"])
      # unknowns: divergence chainage, arc length and radius; the curve must end collinear
      # with the way (bearing, lateral) and a fixed short tangent before the node, so no new
      # straight duplicates the existing track
      TANGENT = 30.0
      def trace_for(s, arc, R):
          x, y, b = G.point_at(ppts, s)
          if div.get("reverse"): b = (b + 180) % 360
          els = copy.deepcopy(a["elements"]); els[0]["curve"]["arc"] = arc
          els[0]["curve"]["radius"] = math.copysign(R, els[0]["curve"]["radius"])
          return G.trace((x, y), b, els[:-1])          # up to the end of the curve
      def error(s, arc, R):
          pts = trace_for(s, arc, R); x, y, brg, _ = pts[-1]
          wb = way_direction_at(tie["way"], tie["node"], brg, "end")
          theta = math.radians(90 - brg)
          tx, ty = x - d * math.sin(theta), y + d * math.cos(theta)     # reference track end
          ux, uy = math.cos(theta), math.sin(theta)                     # travel direction
          lateral = -(nx - tx) * uy + (ny - ty) * ux                    # node's offset left of the track line
          along = (nx - tx) * ux + (ny - ty) * uy                       # node's distance ahead
          return [(brg - wb + 180) % 360 - 180, lateral, along - TANGENT]
      s0 = div["at"] if "at" in div else G.chainage_of(ppts, to_xy(*div["near"]))[0]
      vals = [s0, a["elements"][0]["curve"]["arc"], abs(a["elements"][0]["curve"]["radius"])]
      def solve(J, r):
          M = [row[:] + [-v] for row, v in zip(J, r)]
          for i in range(3):
              piv = max(range(i, 3), key=lambda k: abs(M[k][i])); M[i], M[piv] = M[piv], M[i]
              for k in range(3):
                  if k != i:
                      f = M[k][i] / M[i][i]; M[k] = [mk - f * mi for mk, mi in zip(M[k], M[i])]
          return [M[i][3] / M[i][i] for i in range(3)]
      for it in range(40):
          e0 = error(*vals)
          if max(abs(e0[0]) * 100, abs(e0[1]), abs(e0[2])) < 1e-4: break
          J = [[0.0] * 3 for _ in range(3)]
          for k in range(3):
              v2 = list(vals); h = 1.0; v2[k] += h; e = error(*v2)
              for i in range(3): J[i][k] = (e[i] - e0[i]) / h
          step = solve(J, e0)
          damp = max(1.0, abs(step[0]) / 100, abs(step[1]) / 100, abs(step[2]) / 100)
          vals = [v + st / damp for v, st in zip(vals, step)]
      e = error(*vals)
      div["at"] = vals[0]; a["elements"][0]["curve"]["arc"] = vals[1]   # keep the in-memory model current too
      a["elements"][0]["curve"]["radius"] = math.copysign(vals[2], a["elements"][0]["curve"]["radius"])
      a["elements"][-1]["tangent"] = tangent = TANGENT
      block_start = src.index(f'"{name}": {{')
      block = src[block_start:]
      if '"at":' in block[:block.index('"elements"')]:
          block = re.sub(r'("at": )[\d.]+', rf'\g<1>{vals[0]:.3f}', block, count=1)
      else:
          block = re.sub(r'(\n(\s*)"near": \[[^\]]*\],[^\n]*)', rf'\1\n\2"at": {vals[0]:.3f},   # exact divergence chainage, metres (fit.py)', block, count=1)
      block = re.sub(r'("radius": -?)[\d.]+', rf'\g<1>{vals[2]:.3f}', block, count=1)
      block = re.sub(r'("arc": )[\d.]+', rf'\g<1>{vals[1]:.3f}', block, count=1)
      block = re.sub(r'("tangent": )-?[\d.]+', rf'\g<1>{tangent:.3f}', block, count=1)
      src = src[:block_start] + block
      print(f"{name} end: diverge at {vals[0]:.1f} m, R {vals[2]:.1f} m, arc {vals[1]:.3f} m, tangent {tangent:.0f} m -> residual bearing {e[0]:.2e}°, lateral {e[1]:.2e} m, along {e[2]:.2e} m")

from alignment import station
def fit_station():
  global src
  if "over" in station:
      a = alignments[station["on"]]; E = a["elements"]
      csx = way_segments(station["over"]["way"])
      roads = json.load(open("osm_roads.json"))["elements"]
      bqe = [seg for el in roads if el["type"] == "way" and el["tags"].get("name") == station["over"]["road"]
             for seg in zip([to_xy(p["lon"], p["lat"]) for p in el["geometry"]], [to_xy(p["lon"], p["lat"]) for p in el["geometry"]][1:])]
      extra = station["over"]["tracks"] - a["tracks"]
      band_offset = -extra / 2 * track_spacing        # the six-track centre is right (east) of the main line's centre
      branch = next(b for b in alignments.values() if b.get("diverges_from", {}).get("alignment") == station["on"])
      div = branch["diverges_from"]
      def corridor_at(x, y, brg):
          """centre of the combined corridor (CSX track and BQE median) and the CSX bearing"""
          qc, bc = nearest_on(csx, x, y)
          near2 = sorted(((math.dist((x, y), q), q) for q, _ in (nearest_on([sg], x, y) for sg in bqe)))[:2]
          qb = ((near2[0][1][0] + near2[1][1][0]) / 2, (near2[0][1][1] + near2[1][1][1]) / 2)
          if abs((bc - brg + 180) % 360 - 180) > 90: bc = (bc + 180) % 360
          return ((qc[0] + qb[0]) / 2, (qc[1] + qb[1]) / 2), qc, bc
      def bisect(f, lo, hi):
          flo, fhi = f(lo), f(hi)
          if flo * fhi > 0: return None
          for _ in range(60):
              mid = (lo + hi) / 2; fm = f(mid)
              if flo * fm <= 0: hi, fhi = mid, fm
              else: lo, flo = mid, fm
          return (lo + hi) / 2
      def trace_with(**over):
          els = copy.deepcopy(E)
          for k, v in over.items():
              i, key = k.split("_", 1)
              if key == "arc" or key == "radius": els[int(i)]["curve"][key] = v
              else: els[int(i)][key] = v
          return G.trace(to_xy(*a["start"]), a["bearing"], els)
      c1 = E[1]["curve"]; ls1 = c1["spiral"]; R1 = c1["radius"]
      # --- 1) the first curve: four tracks centred over the CSX track and parallel to it at the divergence
      def arc1_for(target): return math.radians(abs((a["bearing"] - target + 180) % 360 - 180)) * abs(R1) - ls1
      t1, arc1 = E[0]["tangent"], c1["arc"]
      for it in range(6):
          pts = trace_with(**{"0_tangent": t1, "1_arc": arc1, "2_tangent": 3000.0})
          s_div = div["at"] if "at" in div else G.chainage_of(pts, to_xy(*div["near"]))[0]; x, y, brg = G.point_at(pts, s_div)
          _, qc, cb = corridor_at(x, y, brg)
          arc1 = arc1_for(cb)
          def lat1(t):
              pts = trace_with(**{"0_tangent": t, "1_arc": arc1, "2_tangent": 3000.0})
              x, y, brg = G.point_at(pts, s_div)
              return lateral(x, y, brg, corridor_at(x, y, brg)[1])
          t1 = bisect(lat1, 20.0, 2000.0)
          assert t1 is not None, "no first tangent length puts the four tracks over the CSX track"
      pts = trace_with(**{"0_tangent": t1, "1_arc": arc1, "2_tangent": 3000.0})
      x, y, brg = G.point_at(pts, s_div)
      print(f"first curve: tangent {t1:.3f} m, arc {arc1:.3f} m -> over the CSX at the divergence (chainage {s_div:.0f} m), bearing {brg:.3f}° = CSX {cb:.3f}°")
      # --- 2) the bend: starts `bend_after_divergence` past the divergence, turns by the skew
      s_curve1_end = t1 + 2 * ls1 + arc1
      t2 = s_div + station["bend_after_divergence"] - s_curve1_end
      assert t2 > 0, "the bend would start before the first curve ends"
      c2 = E[3]["curve"]
      # --- 3) the station tangent: its length so that the platform is straight, and the band is
      #        centred over the combined corridor at the station centre, which depends on the
      #        chainage where the station centre falls: so choose the bend radius? No: the bend
      #        angle is fixed by the skew and its position by t2, so the band's lateral position at
      #        the station is what it is; report it, and let bend_after_divergence tune it.
      def station_state(arc2, t4=3000.0):
          pts = trace_with(**{"0_tangent": t1, "1_arc": arc1, "2_tangent": t2, "3_arc": arc2, "4_tangent": t4})
          s_st, _ = G.chainage_of(pts, to_xy(*station["near"])); return pts, s_st, G.point_at(pts, s_st)
      # the bend's arc (its angle) so that the six-track centre is over the combined corridor at the station centre
      def lat_station(arc2):
          pts, s_st, (x, y, brg) = station_state(arc2)
          centre, _, _ = corridor_at(x, y, brg)
          return lateral(x, y, brg, centre) - band_offset
      arc2 = bisect(lat_station, 1.0, 1500.0)
      assert arc2 is not None, "no bend angle up to (1500 m + spirals)/R centres the band at the station"
      pts, s_st, (x, y, brg) = station_state(arc2)
      centre, qc, cb = corridor_at(x, y, brg)
      off = lateral(x, y, brg, centre) - band_offset
      s_tan4 = s_curve1_end + t2 + 2 * c2["spiral"] + arc2
      t4 = (s_st + station["length"] / 2 + station["tangent_margin"]) - s_tan4
      if t4 < station["length"] + 2 * station["tangent_margin"]:
          shortfall = station["length"] + 2 * station["tangent_margin"] - t4
          print(f"NOTE: the platform does not fit between the bend and the station centre: it needs the station centre {shortfall:.0f} m further north (bend ends at chainage {s_tan4:.0f} m)")
          t4 = station["length"] + 2 * station["tangent_margin"]
      print(f"bend: R {c2['radius']} m, arc {arc2:.3f} m starting at chainage {s_curve1_end + t2:.0f} m; station at {s_st:.0f} m, bearing {brg:.3f}° (skew {((brg - cb + 180) % 360 - 180):+.2f}°); "
            f"combined-corridor centre is {off:+.2f} m left of the six-track centre")
      E[0]["tangent"], c1["arc"], E[2]["tangent"], c2["arc"], E[4]["tangent"] = t1, arc1, t2, arc2, t4
      # the curve after the station lands on the IND line under Broadway: its angle is the
      # difference of bearings, and the station tangent's length (beyond the platform minimum)
      # slides where it lands: bisect the extra length for lateral = 0
      ind = [seg for wid, el in osmdata.ways.items() if el.get("tags", {}).get("railway") == "subway" and "Queens Boulevard" in el["tags"].get("name", "") for seg in way_segments(wid)]
      cA = E[5]["curve"]; RA = abs(cA["radius"]); lsA = cA["spiral"]
      def after_A(extra, RA=RA):
          els = copy.deepcopy(E); els[4]["tangent"] = t4 + extra
          pre = G.trace(to_xy(*a["start"]), a["bearing"], els[:5]); x, y, brg_in, _ = pre[-1]
          q, wb = nearest_on(ind, x, y)
          if abs((wb - brg_in + 180) % 360 - 180) > 90: wb = (wb + 180) % 360
          turn = (brg_in - wb + 180) % 360 - 180
          els[5]["curve"]["radius"] = RA if turn > 0 else -RA; els[5]["curve"]["arc"] = max(0.0, math.radians(abs(turn)) * RA - lsA)
          pts = G.trace(to_xy(*a["start"]), a["bearing"], els[:6]); x, y, brg, _ = pts[-1]
          q, wb2 = nearest_on(ind, x, y)
          return lateral(x, y, brg, q), els[5]["curve"], wb
      extra = bisect(lambda e: after_A(e)[0], -station["tangent_margin"], 1500.0)
      if extra is None:
          # even the shortest tangent overshoots the line: a tighter curve instead (bisect its radius)
          extra = -station["tangent_margin"]
          RA = bisect(lambda R: after_A(extra, R)[0], 250.0, RA)
          assert RA is not None, "neither the station tangent's length nor the curve's radius (down to 250 m) lands the curve on the IND line"
      lat_ind, cAsolved, wbA = after_A(extra, RA)
      E[4]["tangent"] = t4 + extra; E[5]["curve"].update(cAsolved)
      print(f"up to Broadway: station tangent {t4:.0f}+{extra:.0f} m, curve R {abs(cAsolved['radius']):.0f} m arc {cAsolved['arc']:.1f} m onto the IND line (bearing {wbA:.1f}°), lateral {lat_ind:.2e} m")
      # --- 4) the curve after the station: its radius is a design value in alignment.py; its arc is
      #        set by fit_through_end_ties so that the line lands on the junction tie
      # --- write the numbers back, element by element (each has its own comment marker)
      def setnum(pattern, value):
          global src
          src, n = re.subn(pattern, lambda m: m.group(1) + f"{value:.3f}" + m.group(2), src, count=1)
          assert n == 1, pattern
      setnum(r'(\{"tangent": )[\d.]+(\},\s*\n\s*\{"curve": \{"radius": [-\d.]+, "spiral": 200)', t1)
      setnum(r'("spiral": 200, "arc": )[\d.]+(\}\},\s*# onto the IBX)', arc1)
      setnum(r'(\{"tangent": )[\d.]+(\},\s*# over the IBX)', t2)
      setnum(r'("arc": )[\d.]+(\}\},\s*# the gentle bend)', arc2)
      setnum(r'(\{"tangent": )[\d.]+(\},\s*# through the station)', t4 + extra)
      setnum(r'("radius": )[-\d.]+(, "spiral": 100, "arc": [\d.]+\}\},\s*# up to Broadway)', cAsolved["radius"])
      setnum(r'("spiral": 100, "arc": )[\d.]+(\}\},\s*# up to Broadway)', cAsolved["arc"])


def fit_through_end_ties():
    """end tie of a through alignment: solve the tangent before the last curve and the last
    curve's arc so the reference track is collinear with the way, then the final tangent to the node"""
    global src
    for name, a in alignments.items():
        tie = a.get("ties", {}).get("end")
        if not tie or "diverges_from" in a: continue
        ref = reference(tie); E = a["elements"]; d = track_offset(name, ref["track"])
        nx, ny = to_xy(*ref["node"])
        # The junction curve's angle is fixed by the bearings before and after it (Broadway's
        # and the tie way's), so its arc follows from its design radius; the Broadway straight's
        # length sets where the curve starts and so the sideways landing: bisect it for lateral = 0.
        cj = E[-2]["curve"]; ls = cj["spiral"]; R = abs(cj["radius"])
        def trace_for(tB):
            els = copy.deepcopy(E); els[-3]["tangent"] = tB
            pre = G.trace(to_xy(*a["start"]), a["bearing"], els[:-2]); brg_in = pre[-1][2]
            wb = way_direction_at(ref["way"], ref["node"], (brg_in - 45) % 360, "end")
            turn = (brg_in - wb + 180) % 360 - 180
            els[-2]["curve"]["radius"] = R if turn > 0 else -R; els[-2]["curve"]["arc"] = max(0.0, math.radians(abs(turn)) * R - ls)
            return G.trace(to_xy(*a["start"]), a["bearing"], els), els, turn, brg_in, wb
        def lat_err(tB):
            pts, _, _, _, _ = trace_for(tB); x, y, brg, _ = pts[-1]
            theta = math.radians(90 - brg); tx, ty = x - d * math.sin(theta), y + d * math.cos(theta)
            ux, uy = math.cos(theta), math.sin(theta)
            return -(nx - tx) * uy + (ny - ty) * ux
        lo, hi = 1.0, 3000.0
        flo, fhi = lat_err(lo), lat_err(hi)
        assert flo * fhi < 0, f"{name}: no Broadway straight between {lo:.0f} and {hi:.0f} m lands on the tie (lateral {flo:.1f} .. {fhi:.1f} m)"
        for _ in range(60):
            mid = (lo + hi) / 2; fm = lat_err(mid)
            if flo * fm <= 0: hi, fhi = mid, fm
            else: lo, flo = mid, fm
        tB = (lo + hi) / 2
        pts, els, turn, brg_in, wb = trace_for(tB)
        E[-3]["tangent"] = tB; E[-2]["curve"]["radius"] = els[-2]["curve"]["radius"]; E[-2]["curve"]["arc"] = els[-2]["curve"]["arc"]
        arc = E[-2]["curve"]["arc"]
        def trace_final(): return G.trace(to_xy(*a["start"]), a["bearing"], E)
        vals = [1000.0 / R, arc]
        vals = [1000.0 / R, arc]
        vals = [1000.0 / R, arc]
        vals = [1000.0 / R, arc]
        pts = trace_final(); x, y, brg, _ = pts[-1]
        theta = math.radians(90 - brg); ux, uy = math.cos(theta), math.sin(theta)
        tx, ty = x - d * math.sin(theta), y + d * math.cos(theta)
        E[-1]["tangent"] += (nx - tx) * ux + (ny - ty) * uy
        def setnum(pattern, value):
            global src
            src, n = re.subn(pattern, lambda m: m.group(1) + f"{value:.3f}" + m.group(2), src, count=1); assert n == 1, pattern
        setnum(r'(\{"tangent": )[\d.]+(\},\s*# along Broadway)', tB)
        setnum(r'("radius": )[-\d.]+(, "spiral": 100, "arc": [\d.]+\}\},\s*# down into the junction)', E[-2]["curve"]["radius"])
        setnum(r'("spiral": 100, "arc": )[\d.]+(\}\},\s*# down into the junction)', arc)
        setnum(r'(\{"tangent": )[\d.]+(\},\s*# onto the existing tracks)', E[-1]["tangent"])
        print(f"{name} end: Broadway straight {tB:.0f} m, then turns {turn:+.1f}° from {brg_in:.1f}° to {wb:.1f}° at R {R:.0f} m (arc {arc:.1f} m); final tangent {E[-1]['tangent']:.1f} m; residual lateral {lat_err(tB):.2e} m")

fit_end_ties()        # the branch, against the current main line
fit_station()         # the corridor, bend, station and Broadway, given where the branch diverges
fit_through_end_ties()  # the main line into Sunnyside Junction
fit_end_ties()        # the branch again, against the final main line
open("alignment.py", "w").write(src)
