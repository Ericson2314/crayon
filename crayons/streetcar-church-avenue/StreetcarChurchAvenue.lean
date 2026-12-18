import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Church
Avenue–Linden Boulevard streetcar, 16.8 km: from 4th Avenue by 36th Street station along 39th
Street and Church Avenue across Kensington, Flatbush and East Flatbush, along Linden Boulevard
through Brownsville and East New York, and North Conduit Avenue into Queens to Howard Beach–JFK
Airport. One of the plan's 278 km of streetcars, drawn on its map as a black-and-white dotted
line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street; the
run through Queens to Howard Beach is drawn here too, as one line with the Brooklyn part. -/
namespace StreetcarChurchAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-74.005602, 40.6522912⟩
  bearing := 128.69
  tracks := 2
  elements := [
    .tangent 2292.125,
    .curve 25 10 29.498,   -- left 90.5°
    .tangent 85.759,
    .curve 40 10 21.997,   -- left 45.8°
    .tangent 65.453,
    .curve (-25) 10 20.078,   -- right 68.9°
    .tangent 1213.252,
    .curve (-600) 14 0.669,   -- right 1.4°
    .tangent 730.520,
    .curve (-400) 10 51.602,   -- right 8.8°
    .tangent 17.485,
    .curve (-400) 10 47.797,   -- right 8.3°
    .tangent 139.480,
    .curve (-600) 20 49.964,   -- right 6.7°
    .tangent 2270.308,
    .curve 600 20 101.131,   -- left 11.6°
    .tangent 114.586,
    .curve (-600) 20 91.169,   -- right 10.6°
    .tangent 206.493,
    .curve (-400) 10 71.626,   -- right 11.7°
    .tangent 4.722,
    .curve 400 10 70.869,   -- left 11.6°
    .tangent 110.281,
    .curve 80 10 38.316,   -- left 34.6°
    .tangent 276.412,
    .curve (-60) 10 32.389,   -- right 40.5°
    .tangent 448.254,
    .curve 600 20 110.554,   -- left 12.5°
    .tangent 528.184,
    .curve 150 10 57.392,   -- left 25.7°
    .tangent 107.132,
    .curve 600 20 72.103,   -- left 8.8°
    .tangent 40.201,
    .curve (-80) 10 37.790,   -- right 34.2°
    .tangent 293.597,
    .curve (-200) 10 62.853,   -- right 20.9°
    .tangent 161.468,
    .curve 80 10 20.863,   -- left 22.1°
    .tangent 1.967,
    .curve 100 10 19.677,   -- left 17.0°
    .tangent 1919.625,
    .curve 600 20 109.186,   -- left 12.3°
    .tangent 234.228,
    .curve (-100) 10 44.163,   -- right 31.0°
    .tangent 1153.176,
    .curve 300 10 81.994,   -- left 17.6°
    .tangent 127.249,
    .curve (-150) 10 50.600,   -- right 23.1°
    .tangent 27.878,
    .curve (-200) 10 50.262,   -- right 17.3°
    .tangent 3.167,
    .curve (-300) 10 64.007,   -- right 14.1°
    .tangent 407.817,
    .curve 600 20 23.847,   -- left 4.2°
    .tangent 389.099,
    .curve 600 20 17.536,   -- left 3.6°
    .tangent 195.614,
    .curve 600 20 99.823,   -- left 11.4°
    .tangent 113.080,
    .curve (-25) 10 32.048,   -- right 96.4°
    .tangent 129.080,
    .curve 25 10 28.904,   -- left 89.2°
    .tangent 154.514,
    .curve (-30) 10 18.424,   -- right 54.3°
    .tangent 22.042,
    .curve (-400) 10 59.495,   -- right 10.0°
    .tangent 230.970]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "4th Avenue" ⟨-74.005324, 40.652122⟩,
  stop "6th Avenue" ⟨-74.001488, 40.649803⟩,
  stop "8th Avenue" ⟨-73.997075, 40.647137⟩,
  stop "New Utrecht Avenue" ⟨-73.994296, 40.645458⟩,
  stop "Fort Hamilton Parkway" ⟨-73.990172, 40.642968⟩,
  stop "13th Avenue" ⟨-73.986060, 40.640485⟩,
  stop "14th Avenue" ⟨-73.983231, 40.640625⟩,
  stop "McDonald Avenue" ⟨-73.979183, 40.642906⟩,
  stop "Ocean Parkway" ⟨-73.974225, 40.644985⟩,
  stop "Coney Island Avenue" ⟨-73.970717, 40.646431⟩,
  stop "Argyle Road" ⟨-73.967285, 40.647791⟩,
  stop "East 18th Street" ⟨-73.962811, 40.649543⟩,
  stop "Flatbush Avenue" ⟨-73.957768, 40.650449⟩,
  stop "Rogers Avenue" ⟨-73.952173, 40.650682⟩,
  stop "Nostrand Avenue" ⟨-73.949275, 40.650821⟩,
  stop "Brooklyn Avenue" ⟨-73.943507, 40.651098⟩,
  stop "East 42nd Street" ⟨-73.937785, 40.651390⟩,
  stop "Schenectady Avenue" ⟨-73.933000, 40.651621⟩,
  stop "East 52nd Street" ⟨-73.928562, 40.652168⟩,
  stop "Kings Highway" ⟨-73.921802, 40.652496⟩,
  stop "Remsen Avenue" ⟨-73.919736, 40.652935⟩,
  stop "East 95th Street" ⟨-73.915265, 40.654380⟩,
  stop "Thomas S. Boyland Street" ⟨-73.909478, 40.654523⟩,
  stop "Osborn Street" ⟨-73.904807, 40.655216⟩,
  stop "Hegeman Avenue" ⟨-73.899775, 40.657416⟩,
  stop "Williams Avenue" ⟨-73.895392, 40.657894⟩,
  stop "Pennsylvania Avenue" ⟨-73.890477, 40.658838⟩,
  stop "Van Siclen Avenue" ⟨-73.885639, 40.660913⟩,
  stop "Jerome Street" ⟨-73.882318, 40.662343⟩,
  stop "Linwood Street" ⟨-73.878235, 40.664083⟩,
  stop "Montauk Avenue" ⟨-73.874158, 40.665855⟩,
  stop "Euclid Avenue" ⟨-73.869915, 40.668291⟩,
  stop "Lincoln Avenue" ⟨-73.865288, 40.669265⟩,
  stop "Ruby Street" ⟨-73.859786, 40.670068⟩,
  stop "79th Street" ⟨-73.856049, 40.670603⟩,
  stop "South Conduit Avenue" ⟨-73.849843, 40.671390⟩,
  stop "149th Avenue" ⟨-73.846046, 40.669923⟩,
  stop "Cross Bay Boulevard" ⟨-73.841169, 40.668401⟩,
  stop "Albert Road" ⟨-73.836087, 40.667284⟩,
  stop "99th Street" ⟨-73.834049, 40.665251⟩,
  stop "Howard Beach–JFK Airport" ⟨-73.831983, 40.662259⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-church-avenue"
  output := "streetcar_church_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-74.005602, 40.6522912⟩   -- the start
  view := "14/40.65/-73.95"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarChurchAvenue
