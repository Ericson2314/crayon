import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Red Hook
streetcar, 4.5 km, a branch of the Brooklyn Bridge trunk: from the bridge down Brooklyn Bridge
Boulevard, Adams Street and Boerum Place, west along Atlantic Avenue, and down Columbia Street
to Red Hook. One of the plan's 278 km of streetcars, drawn on its map as a black-and-white
dotted line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street; the
start at the Brooklyn end of the Brooklyn Bridge, where the trunk the plan carries over the
bridge (elevated, subway-surface style) is drawn to by its own crayon. -/
namespace StreetcarRedHook
open Crayon

def line : Alignment := {
  start := some ⟨-73.9894385, 40.700371⟩
  bearing := 129.81
  tracks := 2
  bufferAtStart := some false   -- carries on from the Brooklyn Bridge trunk
  elements := [
    .tangent 11.795,
    .curve (-60) 7 0.074,   -- right 6.8°
    .tangent 32.315,
    .curve (-100) 10 36.989,   -- right 26.9°
    .tangent 3.686,
    .curve (-150) 10 39.754,   -- right 19.0°
    .tangent 689.567,
    .curve (-600) 20 73.054,   -- right 8.9°
    .tangent 40.962,
    .curve (-400) 10 94.188,   -- right 14.9°
    .tangent 147.042,
    .curve (-25) 10 26.909,   -- right 84.6°
    .tangent 751.289,
    .curve 25 10 29.596,   -- left 90.7°
    .tangent 2197.016]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "Tillary Street" ⟨-73.988659, 40.696017⟩,
  stop "Joralemon Street" ⟨-73.989062, 40.691658⟩,
  stop "State Street" ⟨-73.990200, 40.689499⟩,
  stop "Clinton Street" ⟨-73.994635, 40.690317⟩,
  stop "Atlantic Avenue" ⟨-73.999665, 40.691211⟩,
  stop "Kane Street" ⟨-74.001491, 40.687548⟩,
  stop "Union Street" ⟨-74.003100, 40.684187⟩,
  stop "Coles Street" ⟨-74.005327, 40.679551⟩,
  stop "West 9th Street" ⟨-74.006590, 40.676982⟩,
  stop "Red Hook–Bay Street" ⟨-74.008353, 40.673263⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-red-hook"
  output := "streetcar_red_hook.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9894385, 40.700371⟩   -- the start
  view := "14/40.65/-73.95"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarRedHook
