import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the
Hudson-Bergen Light Rail to Newark, 7 km (5 km elevated). The West Side Avenue branch carries
on west past its terminal in one straight, elevated across the Hackensack to Kearny Point,
across the Passaic and the New Jersey Turnpike to Doremus Avenue, and into Newark's
Ironbound in tunnel (St. Charles Street, Wilson Avenue) to a terminal beside Newark Penn
Station.

The map's line is nearly straight, and so is this: the branch's own line from West Side
Avenue, which passes within about 100 m of the map's stations.

Choices made without asking: the stations' names and exact places (the map does not label
new stations; Doremus Avenue is added between Kearny Point and the Ironbound, which the plan's
text names); the branch is single track at West Side Avenue, and the new line is double
track from there (the second track is drawn beside it); the portal at the Ironbound's east
edge; light-rail platforms of 90 m. -/
namespace HblrNewark
open Crayon

def line : Alignment := {
  heading := some 288   -- west, on along the branch
  tracks := 2
  ties := {
    start := [(1, { way := 11633980, node := some ⟨-74.0778009, 40.7122204⟩ })]   -- the West Side Avenue branch, east of the station
  }
  elements := [.tangent 7650]   -- West Side Avenue, Kearny Point, Doremus Avenue, the Ironbound, Newark Penn
  levels := [
    (⟨-74.0870, 40.7146⟩, .bridge),    -- up past West Side Avenue, over the Hackensack
    (⟨-74.1370, 40.7273⟩, .tunnel)]    -- down into the Ironbound
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.5 },
  { ref := "B", outside := some 2, width := 3.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 90, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Kearny Point" ⟨-74.1117, 40.7209⟩,
  station "Doremus Avenue" ⟨-74.1290, 40.7254⟩,
  station "Ironbound–St. Charles Street" ⟨-74.1440, 40.7293⟩,
  station "Wilson Avenue" ⟨-74.1540, 40.7319⟩,
  station "Newark Penn Station" ⟨-74.1620, 40.7339⟩]

def crayon : Crayon := {
  dir := "crayons/hblr-newark"
  output := "hblr_newark.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.0778009, 40.7122204⟩   -- the start tie node
  view := "13.4/40.724/-74.12"
  level := .surface
  replaced := fun _ _ _ => []
}

end HblrNewark
