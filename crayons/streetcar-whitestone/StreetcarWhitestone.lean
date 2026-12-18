import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Whitestone
Bridge line. From West Farms along East 177th Street and the Cross Bronx Expressway's service
roads through Parkchester to the Bruckner interchange, then down the Hutchinson River Expressway
onto the Bronx–Whitestone Bridge.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; the line drawn to the bridge's Bronx approach only,
where the dotted line carries on into Queens (a Queens crayon may carry on from it); across the
Bruckner interchange, where no street runs, a straight line. -/
namespace StreetcarWhitestone
open Crayon

def line : Alignment := {
  start := some ⟨-73.878049, 40.839373⟩   -- East 177th Street at West Farms
  bearing := 189.4943
  tracks := 2
  levels := [(⟨-73.835938, 40.811879⟩, .bridge), (⟨-73.835655, 40.811372⟩, .surface)]
  elements := [
    .tangent 3.181,
    .curve 25 7 0.518,   -- left 17.2°
    .tangent 4.939,
    .curve 60 10 42.881,   -- left 50.5°
    .tangent 274.680,
    .curve 500 10 156.497,   -- left 19.1°
    .tangent 218.983,
    .curve (-500) 10 39.037,   -- right 5.6°
    .tangent 136.082,
    .curve (-500) 10 18.662,   -- right 3.3°
    .tangent 414.063,
    .curve (-400) 10 86.713,   -- right 13.9°
    .tangent 46.371,
    .curve 60 10 28.139,   -- left 36.4°
    .tangent 1.363,
    .curve (-50) 10 38.539,   -- right 55.6°
    .tangent 0.698,
    .curve 200 10 107.010,   -- left 33.5°
    .tangent 718.254,
    .curve 60 10 36.088,   -- left 44.0°
    .tangent 4.658,
    .curve (-60) 10 35.541,   -- right 43.5°
    .tangent 269.917,
    .curve 500 10 111.224,   -- left 13.9°
    .tangent 299.344,
    .curve (-500) 10 664.481,   -- right 77.3°
    .tangent 549.730,
    .curve (-500) 10 65.727,   -- right 8.7°
    .tangent 596.169,
    .curve 400 10 74.649,   -- left 12.1°
    .tangent 12.795,
    .curve 500 10 84.112,   -- left 10.8°
    .tangent 85.099]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Bronx Park Avenue" ⟨-73.87668, 40.83824⟩,
  stop "Noble Avenue" ⟨-73.87135, 40.83656⟩,
  stop "East 174th Street" ⟨-73.86602, 40.83522⟩,
  stop "Newbold Avenue" ⟨-73.85865, 40.83244⟩,
  stop "Powell Avenue" ⟨-73.85338, 40.83089⟩,
  stop "Watson Avenue" ⟨-73.84890, 40.82999⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-whitestone"
  output := "streetcar_whitestone.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.878049, 40.839373⟩   -- the start
  view := "13.2/40.83/-73.845"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarWhitestone
