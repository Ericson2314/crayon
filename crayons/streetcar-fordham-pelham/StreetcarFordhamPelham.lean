import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Fordham Road
and Pelham Parkway line. From West 207th Street in Inwood over the University Heights Bridge,
along West and East Fordham Road past Fordham Plaza, and out Pelham Parkway to the Hutchinson
River Parkway at Pelham Bay.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; the line drawn on Pelham Parkway's main roadway; its
east end, a short stub past the Hutchinson River Parkway that the map draws towards Pelham Bay
Park, traced from the map. -/
namespace StreetcarFordhamPelham
open Crayon

def line : Alignment := {
  start := some ⟨-73.921217, 40.867707⟩   -- West 207th Street at Broadway, Inwood
  bearing := 154.4168
  tracks := 2
  levels := [(⟨-73.915822, 40.863174⟩, .bridge), (⟨-73.914111, 40.862451⟩, .surface)]
  elements := [
    .tangent 311.456,
    .curve 200 10 34.103,   -- left 12.6°
    .tangent 3.178,
    .curve 120 10 38.559,   -- left 23.2°
    .tangent 516.708,
    .curve 400 10 84.745,   -- left 13.6°
    .tangent 38.222,
    .curve 150 10 22.061,   -- left 12.2°
    .tangent 3.746,
    .curve 60 10 32.166,   -- left 40.3°
    .tangent 82.226,
    .curve (-250) 10 80.263,   -- right 20.7°
    .tangent 6.336,
    .curve (-250) 10 69.645,   -- right 18.3°
    .tangent 386.156,
    .curve 500 10 47.628,   -- left 6.6°
    .tangent 48.440,
    .curve (-120) 10 23.499,   -- right 16.0°
    .tangent 2.229,
    .curve (-150) 10 25.685,   -- right 13.6°
    .tangent 52.672,
    .curve 200 10 112.835,   -- left 35.2°
    .tangent 37.367,
    .curve (-400) 10 43.545,   -- right 7.7°
    .tangent 4.021,
    .curve (-200) 10 45.739,   -- right 16.0°
    .tangent 124.648,
    .curve 500 10 44.340,   -- left 6.2°
    .tangent 115.314,
    .curve (-400) 10 157.757,   -- right 24.0°
    .tangent 108.475,
    .curve (-500) 10 23.288,   -- right 3.8°
    .tangent 391.430,
    .curve 300 10 45.443,   -- left 10.6°
    .tangent 6.465,
    .curve 300 10 36.553,   -- left 8.9°
    .tangent 72.228,
    .curve (-500) 10 57.368,   -- right 7.7°
    .tangent 57.387,
    .curve (-500) 10 60.427,   -- right 8.1°
    .tangent 37.296,
    .curve (-500) 10 51.443,   -- right 7.0°
    .tangent 132.816,
    .curve 250 10 64.274,   -- left 17.0°
    .tangent 9.277,
    .curve 150 10 67.675,   -- left 29.7°
    .tangent 52.308,
    .curve 500 10 59.395,   -- left 8.0°
    .tangent 477.607,
    .curve (-500) 10 117.560,   -- right 14.6°
    .tangent 978.087,
    .curve 500 10 25.351,   -- left 4.1°
    .tangent 510.094,
    .curve (-500) 10 53.031,   -- right 7.2°
    .tangent 157.753,
    .curve (-500) 10 43.427,   -- right 6.1°
    .tangent 182.246,
    .curve (-500) 10 25.827,   -- right 4.1°
    .tangent 898.918,
    .curve 500 10 72.775,   -- left 9.5°
    .tangent 5.510,
    .curve 400 10 89.124,   -- left 14.2°
    .tangent 4.710,
    .curve 150 10 81.251,   -- left 34.9°
    .tangent 297.226,
    .curve (-500) 10 141.585,   -- right 17.4°
    .tangent 202.683]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Vermilyea Avenue" ⟨-73.92061, 40.86676⟩,
  stop "9th Avenue" ⟨-73.91706, 40.86369⟩,
  stop "Andrews Avenue North" ⟨-73.90624, 40.86279⟩,
  stop "East Kingsbridge Road" ⟨-73.89374, 40.86194⟩,
  stop "Washington Avenue" ⟨-73.88888, 40.86039⟩,
  stop "White Plains Road" ⟨-73.86762, 40.85725⟩,
  stop "Stillwell Avenue" ⟨-73.83672, 40.85671⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-fordham-pelham"
  output := "streetcar_fordham_pelham.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.921217, 40.867707⟩   -- the start
  view := "12.8/40.86/-73.87"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarFordhamPelham
