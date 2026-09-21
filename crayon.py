"""The pieces the pipeline shares: alignment geometry (tangents and spiral-arc-spiral curves
integrated by curvature into polylines of local metres), the local metre frame, access to the
OpenStreetMap railway data in osm_rail.json, and the existing tracks the proposal replaces."""
import json, math
from alignment import alignments, track_spacing

# --- geometry ---------------------------------------------------------------------------------
STEP = 2.0   # metres between output points

def curvature_profile(elements):
    """-> list of (length, kappa_start, kappa_end) pieces; kappa = 1/R, left positive"""
    pieces = []
    for el in elements:
        if "tangent" in el:
            pieces.append((el["tangent"], 0.0, 0.0))
        else:
            c = el["curve"]; k = 1.0 / c["radius"]; ls = c.get("spiral", 0)
            if ls: pieces.append((ls, 0.0, k))
            if c["arc"] > 0: pieces.append((c["arc"], k, k))
            if ls: pieces.append((ls, k, 0.0))
    return pieces

def trace(start_xy, bearing_deg, elements):
    """-> list of (x, y, bearing_deg, kappa) every STEP metres, plus the end"""
    x, y = start_xy
    theta = math.radians(90 - bearing_deg)      # math angle: east = 0, counter-clockwise
    out = [(x, y, bearing_deg, 0.0)]
    for length, k0, k1 in curvature_profile(elements):
        n = max(1, int(math.ceil(length / STEP)))
        h = length / n
        for i in range(n):
            s0, s1 = i * h, (i + 1) * h
            ka = k0 + (k1 - k0) * (s0 / length)
            kb = k0 + (k1 - k0) * (s1 / length)
            km = (ka + kb) / 2
            theta_mid = theta + km * h / 2
            x += h * math.cos(theta_mid); y += h * math.sin(theta_mid)
            theta += km * h
            out.append((x, y, (90 - math.degrees(theta)) % 360, kb))
    return out

def offset(points, d):
    """polyline parallel to the traced centreline at signed distance d (left positive)"""
    res = []
    for x, y, bearing, _ in points:
        theta = math.radians(90 - bearing)
        res.append((x - d * math.sin(theta), y + d * math.cos(theta)))
    return res

def chainage_of(points, xy):
    """chainage (metres) and index of the traced point nearest to xy"""
    i = min(range(len(points)), key=lambda k: math.dist(points[k][:2], xy))
    return i * STEP, i

def min_radius(elements):
    return min((abs(el["curve"]["radius"]) for el in elements if "curve" in el), default=float("inf"))

def point_at(points, s):
    """(x, y, bearing) at exact chainage s, interpolated between traced points"""
    s = max(0.0, min(s, (len(points) - 1) * STEP))
    i = min(int(s / STEP), len(points) - 2); f = s / STEP - i
    (x0, y0, b0, _), (x1, y1, b1, _) = points[i], points[i + 1]
    db = (b1 - b0 + 180) % 360 - 180
    return x0 + f * (x1 - x0), y0 + f * (y1 - y0), (b0 + f * db) % 360

# --- local metre frame ----------------------------------------------------------------------
# local metres around the first alignment's start (fine at this scale)
LON0, LAT0 = alignments["lirr-main"]["start"]
M_LAT = 111320.0
M_LON = 111320.0 * math.cos(math.radians(LAT0))
to_xy = lambda lon, lat: ((lon - LON0) * M_LON, (lat - LAT0) * M_LAT)
to_lonlat = lambda x, y: [round(LON0 + x / M_LON, 8), round(LAT0 + y / M_LAT, 8)]   # 8 decimals: ~1 mm

def offsets(count):
    return [(i - (count - 1) / 2) * track_spacing for i in range(count)]

# --- OpenStreetMap data ---------------------------------------------------------------------
ways = {el["id"]: el for el in json.load(open("osm_rail.json"))["elements"] if el["type"] == "way"}

def way_nodes(way_id):
    return [(p["lon"], p["lat"]) for p in ways[way_id]["geometry"]]

def node_index(way_id, node):
    """index of the way node closest to `node` (lon, lat); must be within 1 m"""
    pts = way_nodes(way_id)
    i = min(range(len(pts)), key=lambda k: math.dist(pts[k], node))
    if math.dist(pts[i], node) > 1e-5: raise ValueError(f"node {node} is not on way {way_id}")
    return i

def segment_bearing(to_xy, a, b):
    ax, ay = to_xy(*a); bx, by = to_xy(*b)
    return math.degrees(math.atan2(bx - ax, by - ay)) % 360

# --- the existing tracks the proposal replaces ----------------------------------------------
def replaced_ways(to_xy, verbose=False):
  """-> sorted OSM way ids (to_xy: the export's lon/lat -> local metres)"""
  d = json.load(open("osm_rail.json"))["elements"]
  ways = {w["id"]: w for w in d if w["type"] == "way"}
  def xs(w): return [to_xy(p["lon"], p["lat"])[0] for p in w.get("geometry", [])]

  main, pw = alignments["lirr-main"], alignments["lirr-pw"]
  def ties(a, side): return a.get("ties", {}).get(side, {}).get("tracks", {}).values()
  tie_ways = {t["way"] for a in alignments.values() for side in ("start", "end") for t in ties(a, side)}
  def x_of(ts): return min(to_xy(*t["node"])[0] for t in ts if "node" in t)
  # the existing corridor ends where the tails land: the reference tie's node (the ML 1 and
  # ML 2 tails land further west, on their own lines, which are listed by hand below),
  west = to_xy(*main["ties"]["end"]["tracks"][main["ties"]["end"].get("reference", 4)]["node"])[0]
  # and starts at the start ties (Main Line) / the Port Washington ties (the branch)
  east_main = x_of(ties(main, "start"))
  east_pw = x_of(ties(pw, "end"))

  replaced = set()
  for w in d:
      if w["type"] != "way": continue
      t = w.get("tags", {})
      if t.get("railway") != "rail": continue
      line = t.get("ref") or t.get("name")
      if t.get("operator") == "Long Island Rail Road":
          east = {"MLN": east_main, "LIRR Main Line": east_main, "PWS": east_pw}.get(line)
      elif t.get("operator") is None and t.get("service") == "crossover":   # untagged crossovers between those tracks
          east = east_main
      else:
          east = None
      if east is None: continue
      x = xs(w)
      if x and min(x) >= west - 1 and max(x) <= east + 1 and w["id"] not in tie_ways:
          replaced.add(w["id"])

  # the eastern tie ways (the Main Line's start, the Port Washington end) run on west of
  # their tie nodes into the replaced stretch, so they go too; export_geojson.py redraws
  # their kept parts east of the ties
  replaced |= {t["way"] for t in ties(main, "start")} | {t["way"] for t in ties(pw, "end")}

  # Harold: the tails of tracks 1 and 2 land at the west ends of their tie ways, so those
  # ways and the ML 1 / ML 2 pieces between them and the bridge are east of the new tracks;
  # the MOW spur is redrawn as ML 4 (green over it); ML 4 from 8's old merge to the MOW goes;
  # D and terminal track 8 east of the new Y go (their ways span the Y, so the parts that
  # stay are redrawn in green)
  replaced |= {1024878682, 1024878683, 1024878686,   # tie ways whose node is their west end
               46746230, 339978555,                  # old ML 1 / ML 2 from there to the bridge
               339978534, 339978529, 1024878681,     # MOW spur
               339978557, 1024878680, 1024878679,    # ML 4 from 8's old merge to the MOW
               247955456, 565313987}                 # D and 8 east of the Y
  if verbose:
      for i in sorted(replaced):
          t = ways[i]["tags"]; x = xs(ways[i]); print(f"  {i} {t.get('ref') or t.get('name') or t.get('service')} x {min(x):.0f}..{max(x):.0f}")
  return sorted(replaced)
