import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Grand
Concourse line. From Mosholu Parkway down the Grand Concourse, the length of it, to 138th
Street.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; the line drawn down the Concourse's main roadway. -/
namespace StreetcarGrandConcourse
open Crayon

def line : Alignment := {
  start := some ⟨-73.884363, 40.879431⟩   -- Mosholu Parkway at the Grand Concourse
  bearing := 167.1963
  tracks := 2
  elements := [
    .tangent 9.711,
    .curve (-25) 4 0.465,   -- right 10.2°
    .tangent 25.742,
    .curve (-60) 10 33.552,   -- right 41.6°
    .tangent 16.784,
    .curve 150 10 27.338,   -- left 14.3°
    .tangent 2.840,
    .curve 500 10 44.583,   -- left 6.3°
    .tangent 273.740,
    .curve 150 10 28.445,   -- left 14.7°
    .tangent 6.656,
    .curve (-150) 10 33.296,   -- right 16.5°
    .tangent 198.017,
    .curve (-200) 10 52.218,   -- right 17.8°
    .tangent 11.421,
    .curve (-300) 10 60.266,   -- right 13.4°
    .tangent 217.086,
    .curve 400 10 72.588,   -- left 11.8°
    .tangent 7.431,
    .curve 400 10 57.984,   -- left 9.7°
    .tangent 810.525,
    .curve 500 10 51.964,   -- left 7.1°
    .tangent 537.116,
    .curve (-500) 10 18.598,   -- right 3.3°
    .tangent 261.737,
    .curve (-500) 10 37.011,   -- right 5.4°
    .tangent 799.926,
    .curve (-500) 10 64.902,   -- right 8.6°
    .tangent 100.323,
    .curve (-500) 10 43.635,   -- right 6.1°
    .tangent 214.601,
    .curve 300 10 49.664,   -- left 11.4°
    .tangent 12.357,
    .curve 300 10 63.198,   -- left 14.0°
    .tangent 8.662,
    .curve 500 10 46.772,   -- left 6.5°
    .tangent 375.794,
    .curve (-500) 10 51.401,   -- right 7.0°
    .tangent 89.763,
    .curve (-60) 10 32.346,   -- right 40.4°
    .tangent 3.748,
    .curve 80 10 31.511,   -- left 29.7°
    .tangent 75.771,
    .curve (-500) 10 26.300,   -- right 4.2°
    .tangent 506.109,
    .curve 500 10 36.454,   -- left 5.3°
    .tangent 114.133,
    .curve 500 10 57.179,   -- left 7.7°
    .tangent 535.822,
    .curve 200 10 42.418,   -- left 15.0°
    .tangent 4.698,
    .curve (-200) 10 43.740,   -- right 15.4°
    .tangent 238.319,
    .curve 500 10 48.178,   -- left 6.7°
    .tangent 130.736,
    .curve (-500) 10 112.323,   -- right 14.0°
    .tangent 120.442,
    .curve 500 10 88.214,   -- left 11.3°
    .tangent 105.375,
    .curve 150 10 26.313,   -- left 13.9°
    .tangent 1.868,
    .curve (-250) 10 42.380,   -- right 12.0°
    .tangent 471.545]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "East 203rd Street" ⟨-73.88662, 40.87398⟩,
  stop "East Kingsbridge Road" ⟨-73.89416, 40.86608⟩,
  stop "East 188th Street" ⟨-73.89758, 40.86129⟩,
  stop "East 182nd Street" ⟨-73.90061, 40.85599⟩,
  stop "East Burnside Avenue" ⟨-73.90355, 40.85223⟩,
  stop "East Tremont Avenue" ⟨-73.90596, 40.84923⟩,
  stop "East 172nd Street" ⟨-73.91250, 40.84088⟩,
  stop "East Clarke Place" ⟨-73.91551, 40.83702⟩,
  stop "McClellan Street" ⟨-73.91922, 40.83315⟩,
  stop "East 164th Street" ⟨-73.92136, 40.82969⟩,
  stop "East 158th Street" ⟨-73.92355, 40.82545⟩,
  stop "East 153rd Street" ⟨-73.92585, 40.82122⟩,
  stop "East 140th Street" ⟨-73.92879, 40.81487⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-grand-concourse"
  output := "streetcar_grand_concourse.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.884363, 40.879431⟩   -- the start
  view := "13/40.85/-73.905"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarGrandConcourse
