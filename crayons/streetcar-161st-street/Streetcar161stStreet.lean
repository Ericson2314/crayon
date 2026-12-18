import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the 161st Street
crosstown. From Riverside Drive along West 155th Street in Manhattan over the Macombs Dam
Bridge, along East 161st Street past Yankee Stadium and the Concourse, and East 163rd Street to
Hunts Point Avenue.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends. -/
namespace Streetcar161stStreet
open Crayon

def line : Alignment := {
  start := some ⟨-73.948213, 40.83412⟩   -- West 155th Street at Riverside Drive
  bearing := 181.2034
  tracks := 2
  levels := [(⟨-73.934598, 40.828068⟩, .bridge), (⟨-73.928764, 40.829003⟩, .surface)]
  elements := [
    .tangent 3.165,
    .curve 25 5 9.823,   -- left 34.0°
    .tangent 2.712,
    .curve 80 5 30.983,   -- left 25.8°
    .tangent 102.659,
    .curve 500 5 15.580,   -- left 2.4°
    .tangent 1010.520,
    .curve 400 5 235.339,   -- left 34.4°
    .tangent 104.247,
    .curve 500 5 125.531,   -- left 15.0°
    .tangent 63.756,
    .curve (-150) 5 143.176,   -- right 56.6°
    .tangent 59.014,
    .curve 500 5 130.888,   -- left 15.6°
    .tangent 1190.640,
    .curve 100 5 52.607,   -- left 33.0°
    .tangent 1.095,
    .curve 150 5 57.865,   -- left 24.0°
    .tangent 15.563,
    .curve (-150) 5 138.105,   -- right 54.7°
    .tangent 858.240,
    .curve (-100) 5 68.070,   -- right 41.9°
    .tangent 7.573,
    .curve 80 5 77.999,   -- left 59.4°
    .tangent 547.123]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Broadway" ⟨-73.94594, 40.83281⟩,
  stop "Saint Nicholas Avenue" ⟨-73.94137, 40.83089⟩,
  stop "Grand Concourse" ⟨-73.92278, 40.82676⟩,
  stop "Park Avenue" ⟨-73.91662, 40.82500⟩,
  stop "Trinity Avenue" ⟨-73.90576, 40.82335⟩,
  stop "Prospect Avenue" ⟨-73.90062, 40.82211⟩,
  stop "Kelly Street" ⟨-73.89588, 40.82100⟩,
  stop "Simpson Street" ⟨-73.89284, 40.82098⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-161st-street"
  output := "streetcar_161st_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.948213, 40.83412⟩   -- the start
  view := "14/40.826/-73.91"
  level := .surface
  replaced := fun _ _ _ => []
}

end Streetcar161stStreet
