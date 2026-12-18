import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Gun Hill Road
line. From 238th Street (the 1) by Bailey Avenue, Van Cortlandt Avenue and Mosholu Parkway to
Gun Hill Road, along Gun Hill Road to Bartow Avenue and Co-op City, and down to Pelham Parkway
at the Hutchinson River Parkway.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; where the map loops round Co-op City by Asch Loop, the
line kept to Bartow and Baychester Avenues. -/
namespace StreetcarGunHillRoad
open Crayon

def line : Alignment := {
  start := some ⟨-73.898878, 40.884576⟩   -- West 238th Street at Broadway
  bearing := 128.3996
  tracks := 2
  elements := [
    .tangent 9.423,
    .curve 25 1 0.048,   -- left 2.4°
    .tangent 36.194,
    .curve 40 10 10.404,   -- left 29.2°
    .tangent 1.622,
    .curve 30 10 13.053,   -- left 44.0°
    .tangent 111.298,
    .curve (-200) 10 69.474,   -- right 22.8°
    .tangent 24.211,
    .curve (-150) 10 36.809,   -- right 17.9°
    .tangent 0.073,
    .curve (-50) 10 38.657,   -- right 55.8°
    .tangent 104.508,
    .curve (-500) 10 73.157,   -- right 9.5°
    .tangent 46.937,
    .curve 100 10 31.973,   -- left 24.0°
    .tangent 4.137,
    .curve 80 10 38.135,   -- left 34.5°
    .tangent 0.397,
    .curve 250 10 64.634,   -- left 17.1°
    .tangent 194.735,
    .curve (-150) 10 56.876,   -- right 25.5°
    .tangent 4.952,
    .curve (-80) 10 52.586,   -- right 44.8°
    .tangent 98.758,
    .curve (-500) 10 81.249,   -- right 10.5°
    .tangent 80.810,
    .curve 60 10 20.144,   -- left 28.8°
    .tangent 0.053,
    .curve 25 10 20.136,   -- left 69.1°
    .tangent 1.692,
    .curve 50 10 11.709,   -- left 24.9°
    .tangent 386.768,
    .curve (-60) 10 24.058,   -- right 32.5°
    .tangent 4.212,
    .curve (-30) 10 18.410,   -- right 54.3°
    .tangent 172.348,
    .curve 500 10 43.399,   -- left 6.1°
    .tangent 356.710,
    .curve 500 10 158.228,   -- left 19.3°
    .tangent 155.093,
    .curve (-500) 10 39.196,   -- right 5.6°
    .tangent 305.333,
    .curve (-500) 10 31.162,   -- right 4.7°
    .tangent 1566.933,
    .curve (-500) 10 85.099,   -- right 10.9°
    .tangent 935.958,
    .curve 60 10 28.635,   -- left 36.9°
    .tangent 2.179,
    .curve 150 10 42.237,   -- left 20.0°
    .tangent 309.956,
    .curve (-500) 10 36.908,   -- right 5.4°
    .tangent 158.333,
    .curve (-25) 10 20.469,   -- right 69.8°
    .tangent 0.776,
    .curve (-80) 10 17.345,   -- right 19.6°
    .tangent 335.050,
    .curve (-500) 10 28.069,   -- right 4.4°
    .tangent 513.745]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Sedgwick Avenue" ⟨-73.89030, 40.88257⟩,
  stop "East 208th Street" ⟨-73.88346, 40.88078⟩,
  stop "DeKalb Avenue" ⟨-73.88046, 40.88222⟩,
  stop "Kings College Place" ⟨-73.87596, 40.87988⟩,
  stop "Decatur Avenue" ⟨-73.87255, 40.87875⟩,
  stop "Olinville Avenue" ⟨-73.86810, 40.87782⟩,
  stop "Barnes Avenue" ⟨-73.86213, 40.87601⟩,
  stop "Lurting Avenue" ⟨-73.85651, 40.87422⟩,
  stop "Throop Avenue" ⟨-73.85079, 40.87240⟩,
  stop "Dewitt Place" ⟨-73.84519, 40.86993⟩,
  stop "Mickle Avenue" ⟨-73.84067, 40.86758⟩,
  stop "Bruner Avenue" ⟨-73.83566, 40.86752⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-gun-hill-road"
  output := "streetcar_gun_hill_road.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.898878, 40.884576⟩   -- the start
  view := "13/40.875/-73.86"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarGunHillRoad
