import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the
Pennsylvania Avenue streetcar, 4.5 km in its own lanes in East New York, from Broadway
Junction east along Atlantic Avenue and down Pennsylvania Avenue past the 3 at Livonia Avenue
and Linden Boulevard to Gateway Center at Seaview Avenue. One of the plan's 278 km of
streetcars, drawn on its map as a black-and-white dotted line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start;
each curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m
at cross streets, with 40 m side platforms; the terminals, on Atlantic Avenue at Broadway
Junction and on Pennsylvania Avenue at Seaview Avenue (Gateway Center); tracks 3.2 m apart
in the middle of the street. -/
namespace StreetcarPennsylvaniaAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.9037385, 40.6758027⟩
  bearing := 98.80
  tracks := 2
  elements := [
    .tangent 11.054,
    .curve 400 8 0.511,   -- left 1.2°
    .tangent 167.192,
    .curve 600 20 97.899,   -- left 11.3°
    .tangent 225.688,
    .curve (-25) 10 26.037,   -- right 82.6°
    .tangent 1464.601,
    .curve 200 10 55.741,   -- left 18.8°
    .tangent 1427.322,
    .curve 600 20 86.707,   -- left 10.2°
    .tangent 789.621]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "Broadway Junction" ⟨-73.903137, 40.675732⟩,
  stop "Georgia Avenue" ⟨-73.898470, 40.675575⟩,
  stop "Glenmore Avenue" ⟨-73.896132, 40.672927⟩,
  stop "Sutter Avenue" ⟨-73.895166, 40.669149⟩,
  stop "Livonia Avenue" ⟨-73.893987, 40.664531⟩,
  stop "New Lots Avenue" ⟨-73.892954, 40.661639⟩,
  stop "Linden Boulevard" ⟨-73.890367, 40.658387⟩,
  stop "Cozine Avenue" ⟨-73.887089, 40.653972⟩,
  stop "Vandalia Avenue" ⟨-73.884837, 40.650957⟩,
  stop "Schroeders Avenue" ⟨-73.881192, 40.647484⟩,
  stop "Gateway Center" ⟨-73.878150, 40.644730⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-pennsylvania-avenue"
  output := "streetcar_pennsylvania_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9037385, 40.6758027⟩   -- the start
  view := "14/40.663/-73.891"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarPennsylvaniaAvenue
