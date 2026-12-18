import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Rosedale
streetcar, 10.1 km of streetcar, double track on the surface in its own lanes. From Jamaica
Center–Parsons/Archer (the E, J and Z) along Jamaica Avenue and down Guy R. Brewer Boulevard
through South Jamaica, Rochdale Village and Springfield Gardens, across the Belt Parkway, and
east along 147th Avenue through Rosedale to the city line, then up into the Green Acres Mall in
Valley Stream.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It starts at Jamaica Center, where the Kissena Boulevard line ends; the last few
hundred metres into the mall have no public street, so there it follows the drawn line itself. -/
namespace StreetcarRosedale
open Crayon

def line : Alignment := {
  start := some ⟨-73.80053503, 40.70398044⟩   -- Jamaica Center
  bearing := 157.6744
  tracks := 2
  elements := [
    .tangent 48.474,
    .curve 25 0 41.619,   -- left 95.4°
    .tangent 246.069,
    .curve (-30) 0 46.877,   -- right 89.5°
    .tangent 578.700,
    .curve 1000 4 9.568,   -- left 0.8°
    .tangent 1270.363,
    .curve (-200) 5 11.550,   -- right 4.7°
    .tangent 1373.546,
    .curve 150 5 10.639,   -- left 6.0°
    .tangent 1778.225,
    .curve (-80) 0 20.462,   -- right 14.7°
    .tangent 29.131,
    .curve (-100) 5 10.275,   -- right 8.8°
    .tangent 344.351,
    .curve 40 0 50.164,   -- left 71.9°
    .tangent 420.878,
    .curve 150 5 11.223,   -- left 6.2°
    .tangent 394.885,
    .curve (-80) 0 18.678,   -- right 13.4°
    .tangent 333.942,
    .curve 100 5 12.851,   -- left 10.2°
    .tangent 471.988,
    .curve 250 5 12.947,   -- left 4.1°
    .tangent 397.876,
    .curve 100 5 10.757,   -- left 9.0°
    .tangent 159.104,
    .curve (-120) 5 10.699,   -- right 7.5°
    .tangent 315.017,
    .curve 60 0 18.917,   -- left 18.1°
    .tangent 119.916,
    .curve (-60) 0 18.076,   -- right 17.3°
    .tangent 254.605,
    .curve 150 5 12.543,   -- left 6.7°
    .tangent 56.100,
    .curve (-80) 0 14.745,   -- right 10.6°
    .tangent 42.272,
    .curve 150 5 10.041,   -- left 5.7°
    .tangent 349.453,
    .curve 100 5 10.966,   -- left 9.1°
    .tangent 103.036,
    .curve 80 0 41.250,   -- left 29.5°
    .tangent 13.018,
    .curve 50 0 35.287,   -- left 40.4°
    .tangent 14.502,
    .curve 120 5 12.377,   -- left 8.3°
    .tangent 208.073,
    .curve (-120) 5 10.188,   -- right 7.3°
    .tangent 44.093,
    .curve (-120) 5 11.461,   -- right 7.9°
    .tangent 136.497]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Jamaica Center" ⟨-73.80042, 40.70377⟩,
  station "Archer Avenue" ⟨-73.79609, 40.70331⟩,
  station "Tuskegee Airmen Way" ⟨-73.79373, 40.69997⟩,
  station "109th Avenue" ⟨-73.79009, 40.69498⟩,
  station "111th Avenue" ⟨-73.78778, 40.69182⟩,
  station "Linden Boulevard" ⟨-73.78581, 40.68900⟩,
  station "Foch Boulevard" ⟨-73.78301, 40.68428⟩,
  station "119th Drive" ⟨-73.78115, 40.68116⟩,
  station "Baisley Boulevard" ⟨-73.77954, 40.67843⟩,
  station "132nd Avenue" ⟨-73.77717, 40.67529⟩,
  station "137th Avenue" ⟨-73.77453, 40.67184⟩,
  station "North Conduit Avenue" ⟨-73.77156, 40.66798⟩,
  station "Farmers Boulevard" ⟨-73.76885, 40.66445⟩,
  station "181st Street" ⟨-73.76653, 40.66013⟩,
  station "Springfield Boulevard" ⟨-73.76136, 40.65945⟩,
  station "226th Street" ⟨-73.75573, 40.65869⟩,
  station "231st Street" ⟨-73.75000, 40.65777⟩,
  station "Brookville Boulevard" ⟨-73.74505, 40.65738⟩,
  station "243rd Street" ⟨-73.74154, 40.65735⟩,
  station "253rd Street" ⟨-73.73652, 40.65733⟩,
  station "Memphis Avenue" ⟨-73.73165, 40.65753⟩,
  station "Hook Creek Boulevard" ⟨-73.72669, 40.65751⟩,
  station "Green Acres Mall" ⟨-73.72322, 40.66207⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-rosedale"
  output := "streetcar_rosedale.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.80053503, 40.70398044⟩   -- the start
  view := "14.0/40.6809/-73.7618"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarRosedale
