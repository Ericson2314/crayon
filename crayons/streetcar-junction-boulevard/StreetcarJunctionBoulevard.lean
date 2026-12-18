import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Junction
Boulevard streetcar, 8.3 km of streetcar, double track on the surface in its own lanes. From
LaGuardia Airport (the N's station there) down 94th Street and Junction Boulevard through East
Elmhurst, Jackson Heights and Corona, past Junction Boulevard on the 7, to Queens Boulevard at
63rd Drive (the E, F, M and R), then along 63rd Drive and down Woodhaven Boulevard through Rego
Park and Middle Village to Forest Park at Union Turnpike.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. Where the drawn line ends, at Forest Park by their QueensLink, it ends on
Woodhaven Boulevard at Union Turnpike; where it meets the College Point line at Queens
Boulevard, the two are drawn as separate lines. -/
namespace StreetcarJunctionBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.87299488, 40.77269207⟩   -- LaGuardia Airport
  bearing := 258.9183
  tracks := 2
  elements := [
    .tangent 95.416,
    .curve 150 4 10.714,   -- left 5.6°
    .tangent 136.285,
    .curve 60 0 17.283,   -- left 16.5°
    .tangent 3.448,
    .curve 25 0 15.782,   -- left 36.2°
    .tangent 0.506,
    .curve 35 0 19.391,   -- left 31.7°
    .tangent 76.343,
    .curve (-80) 0 15.516,   -- right 11.1°
    .tangent 112.293,
    .curve (-60) 0 18.764,   -- right 17.9°
    .tangent 69.042,
    .curve 80 0 21.593,   -- left 15.5°
    .tangent 7.275,
    .curve 100 5 12.962,   -- left 10.3°
    .tangent 1158.470,
    .curve 80 0 19.789,   -- left 14.2°
    .tangent 788.949,
    .curve 400 5 11.606,   -- left 2.4°
    .tangent 439.243,
    .curve (-80) 0 19.312,   -- right 13.8°
    .tangent 489.331,
    .curve (-100) 5 11.067,   -- right 9.2°
    .tangent 98.559,
    .curve (-200) 5 11.485,   -- right 4.7°
    .tangent 112.364,
    .curve 80 0 22.559,   -- left 16.2°
    .tangent 52.846,
    .curve 200 5 10.872,   -- left 4.5°
    .tangent 428.028,
    .curve 250 5 12.951,   -- left 4.1°
    .tangent 668.303,
    .curve 200 5 10.374,   -- left 4.4°
    .tangent 8.926,
    .curve 80 0 30.581,   -- left 21.9°
    .tangent 0.259,
    .curve (-35) 0 45.275,   -- right 74.1°
    .tangent 474.818,
    .curve 600 5 11.976,   -- left 1.6°
    .tangent 421.227,
    .curve 50 0 52.096,   -- left 59.7°
    .tangent 509.689,
    .curve 250 5 10.390,   -- left 3.5°
    .tangent 454.091,
    .curve (-100) 12 25.674,   -- right 21.6°
    .tangent 48.786,
    .curve (-40) 0 29.202,   -- right 41.8°
    .tangent 3.052,
    .curve 80 0 31.644,   -- left 22.7°
    .tangent 248.634,
    .curve 100 5 10.149,   -- left 8.7°
    .tangent 70.837,
    .curve 60 0 27.251,   -- left 26.0°
    .tangent 1.012,
    .curve (-80) 0 37.147,   -- right 26.6°
    .tangent 340.914,
    .curve 80 0 19.749,   -- left 14.1°
    .tangent 55.125,
    .curve 80 0 19.436,   -- left 13.9°
    .tangent 55.417,
    .curve 25 0 24.488,   -- left 56.1°
    .tangent 0.779,
    .curve 30 0 13.091,   -- left 25.0°
    .tangent 127.171]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "LaGuardia Airport" ⟨-73.87328, 40.77265⟩,
  station "Ditmars Boulevard" ⟨-73.87603, 40.77039⟩,
  station "24th Avenue" ⟨-73.87587, 40.76605⟩,
  station "Astoria Boulevard" ⟨-73.87533, 40.76310⟩,
  station "Northern Boulevard" ⟨-73.87367, 40.75685⟩,
  station "37th Avenue" ⟨-73.87070, 40.75132⟩,
  station "Roosevelt Avenue" ⟨-73.86941, 40.74916⟩,
  station "43rd Avenue" ⟨-73.86806, 40.74560⟩,
  station "Corona Avenue" ⟨-73.86749, 40.74196⟩,
  station "57th Avenue" ⟨-73.86589, 40.73682⟩,
  station "Queens Boulevard" ⟨-73.86292, 40.73103⟩,
  station "Alderton Street" ⟨-73.86476, 40.72637⟩,
  station "64th Road" ⟨-73.86646, 40.72153⟩,
  station "66th Avenue" ⟨-73.86371, 40.71855⟩,
  station "68th Avenue" ⟨-73.86054, 40.71550⟩,
  station "Metropolitan Avenue" ⟨-73.85984, 40.71190⟩,
  station "76th Avenue" ⟨-73.85929, 40.70847⟩,
  station "Forest Park" ⟨-73.85684, 40.70615⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-junction-boulevard"
  output := "streetcar_junction_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.87299488, 40.77269207⟩   -- the start
  view := "13.8/40.7392/-73.8665"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarJunctionBoulevard
