import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Lefferts
Boulevard streetcar, 6.3 km of streetcar, double track on the surface in its own lanes. One of
the three streetcars to JFK: from Kew Gardens–Union Turnpike (the E and F) down Kew Gardens Road
and Lefferts Boulevard through Kew Gardens, Richmond Hill (121st Street on the J) and South
Ozone Park, past Ozone Park–Lefferts Boulevard (the A), to the AirTrain's Lefferts Boulevard
station at the airport's edge.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It ends at the AirTrain's Lefferts Boulevard station, as drawn; the plan links the
three JFK streetcars only through the AirTrain. -/
namespace StreetcarLeffertsBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.83003081, 40.71405751⟩   -- Kew Gardens–Union Turnpike
  bearing := 207.8237
  tracks := 2
  elements := [
    .tangent 40.193,
    .curve 25 0 16.146,   -- left 37.0°
    .tangent 0.439,
    .curve 30 0 12.576,   -- left 24.0°
    .tangent 122.157,
    .curve (-150) 5 12.127,   -- right 6.5°
    .tangent 105.965,
    .curve 80 0 15.521,   -- left 11.1°
    .tangent 88.775,
    .curve (-30) 0 45.211,   -- right 86.3°
    .tangent 265.140,
    .curve 80 0 43.111,   -- left 30.9°
    .tangent 54.038,
    .curve (-80) 0 15.944,   -- right 11.4°
    .tangent 126.604,
    .curve 60 0 19.408,   -- left 18.5°
    .tangent 18.194,
    .curve 80 0 23.382,   -- left 16.7°
    .tangent 51.182,
    .curve (-80) 0 23.206,   -- right 16.6°
    .tangent 11.234,
    .curve (-60) 0 22.945,   -- right 21.9°
    .tangent 8.490,
    .curve (-60) 0 18.429,   -- right 17.6°
    .tangent 56.144,
    .curve 50 0 25.750,   -- left 29.5°
    .tangent 4.288,
    .curve 60 0 23.468,   -- left 22.4°
    .tangent 6.093,
    .curve 80 0 22.948,   -- left 16.4°
    .tangent 517.335,
    .curve 500 5 11.971,   -- left 1.9°
    .tangent 2779.404,
    .curve (-80) 0 46.787,   -- right 33.5°
    .tangent 1375.022,
    .curve 120 5 10.136,   -- left 7.2°
    .tangent 34.216,
    .curve (-120) 5 10.051,   -- right 7.2°
    .tangent 171.741]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Kew Gardens–Union Turnpike" ⟨-73.83009, 40.71332⟩,
  station "Austin Street" ⟨-73.82968, 40.70934⟩,
  station "Metropolitan Avenue" ⟨-73.83177, 40.70615⟩,
  station "85th Avenue" ⟨-73.83213, 40.70281⟩,
  station "Jamaica Avenue" ⟨-73.83091, 40.70004⟩,
  station "Atlantic Avenue" ⟨-73.82805, 40.69415⟩,
  station "101st Avenue" ⟨-73.82600, 40.68996⟩,
  station "Liberty Avenue" ⟨-73.82418, 40.68623⟩,
  station "109th Avenue" ⟨-73.82223, 40.68224⟩,
  station "Linden Boulevard" ⟨-73.82052, 40.67875⟩,
  station "Sutter Avenue" ⟨-73.81978, 40.67418⟩,
  station "135th Avenue" ⟨-73.82090, 40.67054⟩,
  station "North Conduit Avenue" ⟨-73.82228, 40.66609⟩,
  station "Lefferts Boulevard (AirTrain)" ⟨-73.82350, 40.66187⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-lefferts-boulevard"
  output := "streetcar_lefferts_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.83003081, 40.71405751⟩   -- the start
  view := "14.2/40.6879/-73.8260"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarLeffertsBoulevard
