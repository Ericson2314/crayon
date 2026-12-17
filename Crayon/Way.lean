import Crayon.Frame
import Crayon.Osm
/-! An existing track's direction where one of ours ties onto it: shared by the fit and the
planner (`crayon plan`), so that the planner lays out from the start the fit will take. -/
namespace Crayon

/-- bearing of the way segment our tangent overlaps at `node`: for a start tie the segment we
leave along, for an end tie the segment we arrive along (the way may kink at the node);
oriented within 90° of travelBearing -/
def OsmData.wayDirection (osm : OsmData) (fr : Frame) (way : Nat) (node : LonLat) (travelBearing : Float) (atStart : Bool) : Float :=
  let segmentBearing := fr.segmentBearing
  let pts := osm.wayNodes way; let i := osm.nodeIndex way node
  let brg := if i + 1 < pts.size then segmentBearing pts[i]! pts[i + 1]! else segmentBearing pts[i - 1]! pts[i]!
  let forward := Float.abs (turnBetween brg travelBearing) <= deg90   -- does the way run our way?
  -- our tangent overlaps the segment behind the node (end tie) or ahead of it (start tie),
  -- "behind/ahead" in our travel direction
  let useNext := atStart == forward
  let (a, b) :=
    if useNext && i + 1 < pts.size then (pts[i]!, pts[i + 1]!)
    else if !useNext && i > 0 then (pts[i - 1]!, pts[i]!)
    else if i + 1 < pts.size then (pts[i]!, pts[i + 1]!) else (pts[i - 1]!, pts[i]!)
  let brg := segmentBearing a b
  if Float.abs (turnBetween brg travelBearing) <= deg90 then brg else fmod (brg + deg180) deg360

end Crayon
