import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Sutphin
Boulevard streetcar to JFK, 7.7 km of streetcar, double track on the surface in its own lanes.
One of the three streetcars to JFK: from Hillside Avenue at Sutphin Boulevard (the F; the Queens
Boulevard streetcar ends here) down Sutphin Boulevard past Sutphin Boulevard–Archer Avenue–JFK
Airport (the E, J and Z, the LIRR's Jamaica and the AirTrain), down 150th Street and 148th
Street through South Jamaica, across the Belt Parkway and along the JFK Expressway into the
airport, to Terminals 5 and 7.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. Inside the airport there is no street to follow but the expressway, so south of
the Belt Parkway the line follows the drawn line itself; the streets north of it (Sutphin
Boulevard, 150th Street, 148th Street) are chosen by matching the drawn line; it ends at the
drawn line's end, between Terminals 5 and 7. -/
namespace StreetcarSutphinBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.80933815, 40.70500545⟩   -- Sutphin Boulevard
  bearing := 161.3257
  tracks := 2
  elements := [
    .tangent 338.979,
    .curve (-100) 5 11.964,   -- right 9.7°
    .tangent 132.206,
    .curve 100 5 12.098,   -- left 9.8°
    .tangent 103.746,
    .curve 120 5 10.159,   -- left 7.2°
    .tangent 284.623,
    .curve 120 14 30.545,   -- left 21.3°
    .tangent 420.306,
    .curve 80 0 18.513,   -- left 13.3°
    .tangent 127.467,
    .curve (-80) 0 23.701,   -- right 17.0°
    .tangent 82.463,
    .curve (-150) 5 10.193,   -- right 5.8°
    .tangent 88.480,
    .curve (-120) 5 12.451,   -- right 8.3°
    .tangent 179.835,
    .curve 150 4 9.619,   -- left 5.2°
    .tangent 167.082,
    .curve (-150) 4 9.893,   -- right 5.3°
    .tangent 520.934,
    .curve (-80) 0 19.958,   -- right 14.3°
    .tangent 72.567,
    .curve (-80) 0 23.140,   -- right 16.6°
    .tangent 167.772,
    .curve 80 0 19.320,   -- left 13.8°
    .tangent 284.623,
    .curve 250 5 11.219,   -- left 3.7°
    .tangent 243.102,
    .curve 200 5 12.488,   -- left 5.0°
    .tangent 253.078,
    .curve 120 5 10.751,   -- left 7.5°
    .tangent 61.712,
    .curve 80 0 15.447,   -- left 11.1°
    .tangent 122.360,
    .curve (-80) 0 18.992,   -- right 13.6°
    .tangent 4.736,
    .curve (-80) 0 48.384,   -- right 34.7°
    .tangent 803.167,
    .curve (-60) 0 20.706,   -- right 19.8°
    .tangent 23.236,
    .curve (-80) 0 20.718,   -- right 14.8°
    .tangent 200.311,
    .curve 80 0 18.345,   -- left 13.1°
    .tangent 33.485,
    .curve 80 0 23.470,   -- left 16.8°
    .tangent 216.580,
    .curve (-200) 5 12.106,   -- right 4.9°
    .tangent 279.202,
    .curve 80 0 22.635,   -- left 16.2°
    .tangent 34.112,
    .curve 80 0 17.741,   -- left 12.7°
    .tangent 64.319,
    .curve 80 0 22.292,   -- left 16.0°
    .tangent 82.053,
    .curve 80 0 20.842,   -- left 14.9°
    .tangent 33.611,
    .curve 80 0 20.730,   -- left 14.8°
    .tangent 456.035,
    .curve (-80) 0 14.559,   -- right 10.4°
    .tangent 77.977,
    .curve (-80) 0 17.895,   -- right 12.8°
    .tangent 85.940,
    .curve (-80) 0 19.322,   -- right 13.8°
    .tangent 142.383,
    .curve (-80) 0 23.197,   -- right 16.6°
    .tangent 153.110,
    .curve 80 0 46.016,   -- left 33.0°
    .tangent 39.860,
    .curve 60 0 18.448,   -- left 17.6°
    .tangent 55.222,
    .curve 100 14 29.637,   -- left 25.0°
    .tangent 136.943,
    .curve (-80) 0 14.602,   -- right 10.5°
    .tangent 41.971,
    .curve (-80) 0 20.899,   -- right 15.0°
    .tangent 209.365]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Sutphin Boulevard" ⟨-73.80924, 40.70479⟩,
  station "Archer Avenue" ⟨-73.80760, 40.70038⟩,
  station "Liberty Avenue" ⟨-73.80446, 40.69620⟩,
  station "107th Avenue" ⟨-73.80125, 40.69404⟩,
  station "109th Avenue" ⟨-73.79819, 40.69180⟩,
  station "110th Road" ⟨-73.79619, 40.68936⟩,
  station "Linden Boulevard" ⟨-73.79390, 40.68632⟩,
  station "116th Avenue" ⟨-73.79261, 40.68267⟩,
  station "120th Avenue" ⟨-73.79120, 40.67799⟩,
  station "Rockaway Boulevard" ⟨-73.78820, 40.67278⟩,
  station "North Conduit Avenue" ⟨-73.78939, 40.66685⟩,
  station "148th Street" ⟨-73.79206, 40.66325⟩,
  station "South Cargo Road" ⟨-73.78972, 40.65499⟩,
  station "JFK Airport–Terminals 5 and 7" ⟨-73.77979, 40.64702⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-sutphin-boulevard"
  output := "streetcar_sutphin_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.80933815, 40.70500545⟩   -- the start
  view := "14.0/40.6759/-73.7944"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarSutphinBoulevard
