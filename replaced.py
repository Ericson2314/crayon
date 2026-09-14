"""the OSM way ids of the existing tracks the proposal replaces; export_geojson.py lists
them in the GeoJSON's `hides`, and OpenRailwayMap hides them under the overlay. The rule:
every LIRR Main Line / Port Washington Branch track between the Jackson Heights start ties
and the Harold end ties, plus the pieces at Harold that the new junction does away with."""
import json
from alignment import alignments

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

if __name__ == "__main__":
  from export_geojson import to_xy
  print(len(replaced_ways(to_xy, verbose=True)), "ways")
