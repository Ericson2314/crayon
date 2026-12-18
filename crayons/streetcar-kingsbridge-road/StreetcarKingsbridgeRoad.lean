import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Kingsbridge
Road line. From Marble Hill (the 1 and Metro-North) along West and East Kingsbridge Road to
Fordham Road.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends. -/
namespace StreetcarKingsbridgeRoad
open Crayon

def line : Alignment := {
  start := some ⟨-73.910434, 40.874336⟩   -- Marble Hill
  bearing := 71.2081
  tracks := 2
  elements := [
    .tangent 18.037,
    .curve 150 5 16.927,   -- left 8.4°
    .tangent 0.079,
    .curve (-25) 5 24.696,   -- right 68.1°
    .tangent 2.816,
    .curve 500 5 209.500,   -- left 24.6°
    .tangent 74.498,
    .curve (-300) 5 76.465,   -- right 15.6°
    .tangent 46.134,
    .curve (-80) 5 34.876,   -- right 28.6°
    .tangent 1.462,
    .curve (-100) 5 43.049,   -- right 27.5°
    .tangent 120.912,
    .curve 200 5 105.181,   -- left 31.6°
    .tangent 43.842,
    .curve 250 5 64.947,   -- left 16.0°
    .tangent 8.996,
    .curve 300 5 67.300,   -- left 13.8°
    .tangent 35.150,
    .curve 500 5 82.784,   -- left 10.1°
    .tangent 256.330,
    .curve (-500) 5 119.702,   -- right 14.3°
    .tangent 221.279,
    .curve (-120) 5 47.124,   -- right 24.9°
    .tangent 5.502,
    .curve (-50) 5 46.351,   -- right 58.8°
    .tangent 12.215,
    .curve 400 5 185.064,   -- left 27.2°
    .tangent 60.029]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Reservoir Avenue" ⟨-73.89942, 40.86790⟩,
  stop "Creston Avenue" ⟨-73.89545, 40.86661⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-kingsbridge-road"
  output := "streetcar_kingsbridge_road.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.910434, 40.874336⟩   -- the start
  view := "14/40.868/-73.9"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarKingsbridgeRoad
