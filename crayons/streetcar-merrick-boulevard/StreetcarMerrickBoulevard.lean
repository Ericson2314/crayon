import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Merrick
Boulevard streetcar, 7.5 km of streetcar, double track on the surface in its own lanes. From
Jamaica Center–Parsons/Archer (the E, J and Z) along Jamaica Avenue and down Merrick Boulevard
through St. Albans, Springfield Gardens and Laurelton to the city line, beside their Cambria
Heights subway as far as St. Albans.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It starts at Jamaica Center, where the Kissena Boulevard line ends; the drawn line
runs beside their subway's on the map, so it is matched to Merrick Boulevard and Jamaica Avenue
only; it ends where Merrick Boulevard reaches the city line. -/
namespace StreetcarMerrickBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.80053503, 40.70398044⟩   -- Jamaica Center
  bearing := 157.6744
  tracks := 2
  elements := [
    .tangent 48.465,
    .curve 25 0 41.632,   -- left 95.4°
    .tangent 536.934,
    .curve (-30) 0 45.424,   -- right 86.8°
    .tangent 403.374,
    .curve 120 5 10.447,   -- left 7.4°
    .tangent 498.991,
    .curve 150 5 10.514,   -- left 5.9°
    .tangent 52.467,
    .curve 80 0 23.493,   -- left 16.8°
    .tangent 167.288,
    .curve (-80) 0 20.518,   -- right 14.7°
    .tangent 214.689,
    .curve (-80) 0 19.249,   -- right 13.8°
    .tangent 279.996,
    .curve (-400) 5 10.382,   -- right 2.2°
    .tangent 564.952,
    .curve 60 0 29.014,   -- left 27.7°
    .tangent 0.829,
    .curve (-80) 0 33.563,   -- right 24.0°
    .tangent 57.536,
    .curve 120 5 10.708,   -- left 7.5°
    .tangent 75.682,
    .curve 150 4 9.788,   -- left 5.3°
    .tangent 385.405,
    .curve 150 5 11.154,   -- left 6.2°
    .tangent 219.275,
    .curve 600 5 10.208,   -- left 1.5°
    .tangent 259.486,
    .curve 250 5 10.623,   -- left 3.6°
    .tangent 538.602,
    .curve (-250) 5 11.938,   -- right 3.9°
    .tangent 96.917,
    .curve 80 0 23.747,   -- left 17.0°
    .tangent 32.388,
    .curve 100 12 25.714,   -- left 21.6°
    .tangent 26.991,
    .curve 100 13 28.034,   -- left 23.5°
    .tangent 216.625,
    .curve (-100) 5 11.068,   -- right 9.2°
    .tangent 53.738,
    .curve (-80) 0 20.641,   -- right 14.8°
    .tangent 52.101,
    .curve (-80) 0 14.457,   -- right 10.4°
    .tangent 162.203,
    .curve (-80) 0 20.330,   -- right 14.6°
    .tangent 588.474,
    .curve (-600) 5 11.770,   -- right 1.6°
    .tangent 801.200,
    .curve (-80) 0 15.691,   -- right 11.2°
    .tangent 172.619,
    .curve 80 0 15.644,   -- left 11.2°
    .tangent 51.424,
    .curve 80 0 20.764,   -- left 14.9°
    .tangent 58.670,
    .curve 120 14 30.652,   -- left 21.3°
    .tangent 177.607]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Jamaica Center" ⟨-73.80042, 40.70377⟩,
  station "165th Street" ⟨-73.79488, 40.70547⟩,
  station "Liberty Avenue" ⟨-73.79104, 40.70220⟩,
  station "Hendrickson Place" ⟨-73.78770, 40.69899⟩,
  station "Brinkerhoff Avenue" ⟨-73.78266, 40.69577⟩,
  station "Linden Boulevard" ⟨-73.77931, 40.69163⟩,
  station "Foch Boulevard" ⟨-73.77484, 40.68709⟩,
  station "Baisley Boulevard" ⟨-73.76968, 40.68380⟩,
  station "Selover Road" ⟨-73.76548, 40.68165⟩,
  station "Farmers Boulevard" ⟨-73.76135, 40.67967⟩,
  station "Montauk Street" ⟨-73.75743, 40.67956⟩,
  station "Springfield Boulevard" ⟨-73.75346, 40.68018⟩,
  station "220th Street" ⟨-73.74924, 40.67909⟩,
  station "225th Street" ⟨-73.74475, 40.67765⟩,
  station "230th Street" ⟨-73.74045, 40.67619⟩,
  station "234th Street" ⟨-73.73607, 40.67455⟩,
  station "Laurelton–243rd Street" ⟨-73.73094, 40.67389⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-merrick-boulevard"
  output := "streetcar_merrick_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.80053503, 40.70398044⟩   -- the start
  view := "14.1/40.6897/-73.7656"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarMerrickBoulevard
