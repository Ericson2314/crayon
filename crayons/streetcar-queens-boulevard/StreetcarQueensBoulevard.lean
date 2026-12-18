import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Queens
Boulevard streetcar, 12.9 km of streetcar, double track on the surface in its own lanes. The
Queensboro Bridge streetcar's Queens part: from the bridge's Queens end at Queens Plaza, under
the 7 along Queens Boulevard through Sunnyside and Woodside, down Queens Boulevard through
Elmhurst, Rego Park, Forest Hills, Kew Gardens and Briarwood, and along Hillside Avenue to
Sutphin Boulevard in Jamaica, where the line to JFK goes on south.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It starts where the bridge's own crayon ends, at the bridge's Queens end; Queens
Boulevard is a divided street with service roads, and the line follows its main carriageway's
centreline rather than the median; it ends at Sutphin Boulevard, where the dotted line on the
map meets the one down Sutphin Boulevard to JFK. -/
namespace StreetcarQueensBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.94243431, 40.75132549⟩   -- Queens Plaza
  bearing := 120.3546
  tracks := 2
  elements := [
    .tangent 408.525,
    .curve (-80) 0 40.657,   -- right 29.1°
    .tangent 19.832,
    .curve 50 0 34.609,   -- left 39.7°
    .tangent 1.563,
    .curve (-60) 0 33.826,   -- right 32.3°
    .tangent 471.285,
    .curve 80 0 22.455,   -- left 16.1°
    .tangent 17.612,
    .curve 80 0 38.131,   -- left 27.3°
    .tangent 1410.141,
    .curve (-200) 5 10.639,   -- right 4.5°
    .tangent 115.172,
    .curve 200 4 10.548,   -- left 4.2°
    .tangent 1354.302,
    .curve (-200) 5 12.475,   -- right 5.0°
    .tangent 1783.380,
    .curve (-60) 0 19.617,   -- right 18.7°
    .tangent 52.423,
    .curve (-80) 0 14.721,   -- right 10.5°
    .tangent 182.528,
    .curve 100 5 10.011,   -- left 8.6°
    .tangent 86.193,
    .curve 80 0 17.108,   -- left 12.3°
    .tangent 465.178,
    .curve (-120) 5 11.972,   -- right 8.1°
    .tangent 99.984,
    .curve (-150) 4 9.773,   -- right 5.3°
    .tangent 199.533,
    .curve 100 5 12.593,   -- left 10.1°
    .tangent 1248.060,
    .curve (-80) 0 20.292,   -- right 14.5°
    .tangent 125.837,
    .curve (-80) 0 17.080,   -- right 12.2°
    .tangent 145.732,
    .curve 100 5 10.866,   -- left 9.1°
    .tangent 125.278,
    .curve 80 0 17.814,   -- left 12.8°
    .tangent 1154.909,
    .curve (-120) 5 11.621,   -- right 7.9°
    .tangent 168.811,
    .curve (-150) 5 10.400,   -- right 5.9°
    .tangent 388.450,
    .curve 80 0 21.968,   -- left 15.7°
    .tangent 937.532,
    .curve (-300) 5 12.472,   -- right 3.3°
    .tangent 143.224,
    .curve (-100) 5 10.877,   -- right 9.1°
    .tangent 101.587,
    .curve (-80) 0 15.263,   -- right 10.9°
    .tangent 89.657,
    .curve (-80) 0 14.918,   -- right 10.7°
    .tangent 455.079,
    .curve 30 0 43.448,   -- left 83.0°
    .tangent 551.807]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Queens Plaza" ⟨-73.94218, 40.75121⟩,
  station "Jackson Avenue" ⟨-73.93699, 40.74853⟩,
  station "Skillman Avenue" ⟨-73.93442, 40.74603⟩,
  station "33rd Street" ⟨-73.93164, 40.74483⟩,
  station "40th Street" ⟨-73.92424, 40.74397⟩,
  station "46th Street" ⟨-73.91866, 40.74332⟩,
  station "52nd Street" ⟨-73.91292, 40.74255⟩,
  station "58th Street" ⟨-73.90749, 40.74190⟩,
  station "65th Place" ⟨-73.89960, 40.74095⟩,
  station "69th Street" ⟨-73.89591, 40.74031⟩,
  station "74th Street" ⟨-73.88977, 40.73915⟩,
  station "Cornish Avenue" ⟨-73.88372, 40.73801⟩,
  station "Grand Avenue" ⟨-73.87756, 40.73674⟩,
  station "57th Avenue" ⟨-73.87372, 40.73457⟩,
  station "Woodhaven Boulevard" ⟨-73.87044, 40.73354⟩,
  station "62nd Avenue" ⟨-73.86656, 40.73185⟩,
  station "63rd Drive" ⟨-73.86232, 40.73015⟩,
  station "65th Road" ⟨-73.85807, 40.72860⟩,
  station "67th Avenue" ⟨-73.85378, 40.72704⟩,
  station "Yellowstone Boulevard" ⟨-73.84749, 40.72311⟩,
  station "71st Avenue" ⟨-73.84394, 40.72152⟩,
  station "Ascan Avenue" ⟨-73.83974, 40.71963⟩,
  station "76th Road" ⟨-73.83504, 40.71729⟩,
  station "80th Road" ⟨-73.83005, 40.71403⟩,
  station "Hoover Avenue" ⟨-73.82532, 40.71206⟩,
  station "Main Street" ⟨-73.81997, 40.70976⟩,
  station "86th Road" ⟨-73.81710, 40.70710⟩,
  station "139th Street" ⟨-73.81447, 40.70444⟩,
  station "Sutphin Boulevard" ⟨-73.80900, 40.70596⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-queens-boulevard"
  output := "streetcar_queens_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.94243431, 40.75132549⟩   -- the start
  view := "13.2/40.7278/-73.8756"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarQueensBoulevard
