import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Southern
Boulevard and Hunts Point line. From Fordham Road down Southern Boulevard past the Bronx Zoo and
Crotona Park, down Hunts Point Avenue and round the Hunts Point food markets by Halleck Street
and Food Center Drive.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; the loop round the markets drawn as a one-way run
ending where it began. -/
namespace StreetcarSouthernBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.880743, 40.856703⟩   -- Southern Boulevard at Fordham Road
  bearing := 189.7144
  tracks := 2
  elements := [
    .tangent 15.673,
    .curve (-120) 5 0.056,   -- right 2.4°
    .tangent 946.426,
    .curve (-500) 10 135.714,   -- right 16.7°
    .tangent 155.466,
    .curve 500 10 162.769,   -- left 19.8°
    .tangent 403.981,
    .curve (-500) 10 119.736,   -- right 14.9°
    .tangent 967.309,
    .curve 500 10 188.357,   -- left 22.7°
    .tangent 497.872,
    .curve 500 10 28.673,   -- left 4.4°
    .tangent 288.584,
    .curve 300 10 185.115,   -- left 37.3°
    .tangent 88.706,
    .curve (-500) 10 113.743,   -- right 14.2°
    .tangent 231.281,
    .curve 500 10 91.498,   -- left 11.6°
    .tangent 839.177,
    .curve (-500) 10 212.279,   -- right 25.5°
    .tangent 219.350,
    .curve 60 10 75.045,   -- left 81.2°
    .tangent 48.838,
    .curve (-150) 10 43.755,   -- right 20.5°
    .tangent 4.360,
    .curve (-80) 10 34.880,   -- right 32.1°
    .tangent 217.679,
    .curve 150 10 26.980,   -- left 14.1°
    .tangent 4.740,
    .curve 80 10 30.812,   -- left 29.2°
    .tangent 2.692,
    .curve 100 10 49.929,   -- left 34.3°
    .tangent 1.539,
    .curve 120 10 52.999,   -- left 30.1°
    .tangent 194.256,
    .curve 150 10 45.215,   -- left 21.1°
    .tangent 1.165,
    .curve 120 10 58.427,   -- left 32.7°
    .tangent 340.953,
    .curve 60 10 26.175,   -- left 34.5°
    .tangent 1.326,
    .curve 80 10 39.601,   -- left 35.5°
    .tangent 43.148]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "East 185th Street" ⟨-73.88199, 40.85223⟩,
  stop "East 180th Street" ⟨-73.88447, 40.84598⟩,
  stop "East Tremont Avenue" ⟨-73.88567, 40.84272⟩,
  stop "Boston Road" ⟨-73.88774, 40.83740⟩,
  stop "East 172nd Street" ⟨-73.88973, 40.83406⟩,
  stop "Home Street" ⟨-73.89189, 40.82855⟩,
  stop "Aldus Street" ⟨-73.89179, 40.82308⟩,
  stop "Bruckner Boulevard" ⟨-73.89048, 40.82004⟩,
  stop "Faile Street" ⟨-73.88696, 40.81570⟩,
  stop "Randall Avenue" ⟨-73.88376, 40.81254⟩,
  stop "Viele Avenue" ⟨-73.87987, 40.80755⟩,
  stop "Hunts Point Co-Op Market" ⟨-73.87203, 40.80851⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-southern-boulevard"
  output := "streetcar_southern_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.880743, 40.856703⟩   -- the start
  view := "13/40.83/-73.885"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarSouthernBoulevard
