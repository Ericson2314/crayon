import Crayon.Design
import Crayon.Frame
import Crayon.Osm
import Crayon.Resolve
/-! A crayon: one proposal's data, which the tool (fit, export, test) works on. -/
namespace Crayon

structure Crayon where
  /-- the directory (relative to the repository root) with the crayon's OSM extracts,
  `fit.json` and output -/
  dir : String
  /-- the output GeoJSON's file name, in `dir` -/
  output : String
  alignments : List (String × Alignment)
  /-- the through alignment the others diverge from (whose end ties get the ladder of tails) -/
  main : String
  station : Option Station := none
  extras : List Extra := []
  /-- metres between track centres -/
  trackSpacing : Float
  /-- the metre frame's origin: a design point of the crayon -/
  origin : LonLat
  /-- the map view of the link, `zoom/lat/lon` -/
  view : String
  /-- the level the new tracks start at (an alignment's `levels` change it along the way) -/
  level : Level := .surface
  /-- the existing tracks the overlay hides (the OSM data, the frame, the resolved alignments) -/
  replaced : OsmData → Frame → Alignments → List Nat

/-- everything a run needs: the crayon, its frame and its OSM data -/
structure Ctx where
  c : Crayon
  fr : Frame
  osm : OsmData

def Crayon.path (c : Crayon) (file : String) : System.FilePath := System.FilePath.mk c.dir / file

def Ctx.load (c : Crayon) : IO Ctx := do
  let osm ← loadOsm (c.path "osm_rail.json")
  return { c, fr := Frame.ofOrigin c.origin, osm }

end Crayon
