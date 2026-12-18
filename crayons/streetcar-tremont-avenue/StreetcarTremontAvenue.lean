import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Tremont Avenue
line. From Fort Washington Avenue along West 181st Street in Washington Heights over the
Washington Bridge, up University Avenue and along West and East Tremont Avenue through Tremont,
West Farms and Westchester Square to Throgs Neck, ending at Harding Avenue.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; the bridge drawn as a bridge, the rest at street
level. -/
namespace StreetcarTremontAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.940727, 40.85132⟩   -- West 181st Street at Fort Washington Avenue
  bearing := 86.931
  tracks := 2
  levels := [(⟨-73.930764, 40.848044⟩, .bridge), (⟨-73.922380, 40.845047⟩, .surface)]
  elements := [
    .tangent 6.956,
    .curve (-25) 3 0.564,   -- right 8.2°
    .tangent 17.379,
    .curve (-500) 5 132.294,   -- right 15.7°
    .tangent 240.410,
    .curve (-500) 5 67.335,   -- right 8.3°
    .tangent 383.305,
    .curve (-500) 5 14.164,   -- right 2.2°
    .tangent 579.907,
    .curve (-500) 5 83.292,   -- right 10.1°
    .tangent 58.107,
    .curve 120 5 41.730,   -- left 22.3°
    .tangent 0.183,
    .curve 30 5 37.280,   -- left 80.7°
    .tangent 105.708,
    .curve (-500) 5 159.219,   -- right 18.8°
    .tangent 585.720,
    .curve (-60) 5 24.959,   -- right 28.6°
    .tangent 1.167,
    .curve (-50) 5 26.388,   -- right 36.0°
    .tangent 46.809,
    .curve 120 5 56.305,   -- left 29.3°
    .tangent 16.156,
    .curve 120 5 55.264,   -- left 28.8°
    .tangent 1.155,
    .curve 150 5 56.575,   -- left 23.5°
    .tangent 86.848,
    .curve (-100) 5 55.702,   -- right 34.8°
    .tangent 5.869,
    .curve (-150) 5 56.463,   -- right 23.5°
    .tangent 16.032,
    .curve (-120) 5 47.201,   -- right 24.9°
    .tangent 6.256,
    .curve (-250) 5 59.522,   -- right 14.8°
    .tangent 137.142,
    .curve (-500) 5 96.127,   -- right 11.6°
    .tangent 0.599,
    .curve 400 5 221.471,   -- left 32.4°
    .tangent 93.741,
    .curve (-500) 5 136.416,   -- right 16.2°
    .tangent 25.266,
    .curve 500 5 116.182,   -- left 13.9°
    .tangent 71.795,
    .curve 500 5 39.488,   -- left 5.1°
    .tangent 235.201,
    .curve 500 5 49.566,   -- left 6.3°
    .tangent 90.932,
    .curve (-500) 5 210.206,   -- right 24.7°
    .tangent 1040.448,
    .curve 400 5 144.645,   -- left 21.4°
    .tangent 63.462,
    .curve 300 5 80.132,   -- left 16.3°
    .tangent 18.166,
    .curve (-500) 5 66.421,   -- right 8.2°
    .tangent 516.855,
    .curve 500 5 211.236,   -- left 24.8°
    .tangent 357.317,
    .curve (-500) 5 108.646,   -- right 13.0°
    .tangent 1139.003,
    .curve (-500) 5 35.037,   -- right 4.6°
    .tangent 64.235,
    .curve (-400) 5 231.910,   -- right 33.9°
    .tangent 87.263,
    .curve (-500) 5 69.002,   -- right 8.5°
    .tangent 147.780,
    .curve 100 5 49.252,   -- left 31.1°
    .tangent 3.818,
    .curve 200 5 52.701,   -- left 16.5°
    .tangent 79.352,
    .curve (-200) 5 86.883,   -- right 26.3°
    .tangent 0.201,
    .curve (-250) 5 122.882,   -- right 29.3°
    .tangent 283.539,
    .curve (-500) 5 100.854,   -- right 12.1°
    .tangent 74.466,
    .curve 500 5 306.550,   -- left 35.7°
    .tangent 12.467,
    .curve (-500) 5 300.997,   -- right 35.1°
    .tangent 351.761,
    .curve 500 5 26.691,   -- left 3.6°
    .tangent 298.293,
    .curve 500 5 35.587,   -- left 4.7°
    .tangent 279.207,
    .curve (-500) 5 143.117,   -- right 17.0°
    .tangent 870.119]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Fort Washington Avenue" ⟨-73.93828, 40.85091⟩,
  stop "Saint Nicholas Avenue" ⟨-73.93373, 40.84932⟩,
  stop "Featherbed Lane" ⟨-73.92062, 40.84680⟩,
  stop "Macombs Road" ⟨-73.91641, 40.84969⟩,
  stop "Walton Avenue" ⟨-73.90842, 40.85133⟩,
  stop "Washington Avenue" ⟨-73.89806, 40.84703⟩,
  stop "Crotona Avenue" ⟨-73.89114, 40.84542⟩,
  stop "Southern Boulevard" ⟨-73.88567, 40.84272⟩,
  stop "Morris Park Avenue" ⟨-73.87359, 40.83980⟩,
  stop "Beach Avenue" ⟨-73.86741, 40.84030⟩,
  stop "Dogwood Drive" ⟨-73.86177, 40.84156⟩,
  stop "Elm Drive" ⟨-73.85620, 40.84219⟩,
  stop "Saint Peters Avenue" ⟨-73.85052, 40.84279⟩,
  stop "Lane Avenue" ⟨-73.84334, 40.84145⟩,
  stop "Ericson Place" ⟨-73.83693, 40.83971⟩,
  stop "Otis Avenue" ⟨-73.82766, 40.83236⟩,
  stop "Scott Place" ⟨-73.82416, 40.82847⟩,
  stop "Randall Avenue" ⟨-73.82168, 40.82621⟩,
  stop "Dewey Avenue" ⟨-73.81915, 40.82229⟩,
  stop "Miles Avenue" ⟨-73.81723, 40.81905⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-tremont-avenue"
  output := "streetcar_tremont_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.940727, 40.85132⟩   -- the start
  view := "12.6/40.845/-73.86"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarTremontAvenue
