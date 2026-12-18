import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Union Turnpike
streetcar, 11.7 km of streetcar, double track on the surface in its own lanes. From Queens
Boulevard at Kew Gardens–Union Turnpike (the E and F) east along Union Turnpike through Kew
Gardens Hills, Fresh Meadows, Hollis Hills, Bellerose and Glen Oaks to Lakeville Road at the
city line.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. The drawn line turns a short way north up Lakeville Road at its end; here it ends
on Union Turnpike at Lakeville Road. -/
namespace StreetcarUnionTurnpike
open Crayon

def line : Alignment := {
  start := some ⟨-73.82874517, 40.71485793⟩   -- Kew Gardens–Union Turnpike
  bearing := 71.7391
  tracks := 2
  elements := [
    .tangent 502.325,
    .curve (-80) 0 15.161,   -- right 10.9°
    .tangent 50.908,
    .curve (-100) 5 12.563,   -- right 10.1°
    .tangent 87.250,
    .curve 80 0 22.462,   -- left 16.1°
    .tangent 13.294,
    .curve 60 0 19.955,   -- left 19.1°
    .tangent 35.679,
    .curve 80 0 17.702,   -- left 12.7°
    .tangent 89.846,
    .curve (-40) 0 21.957,   -- right 31.5°
    .tangent 122.028,
    .curve 150 5 11.570,   -- left 6.3°
    .tangent 708.662,
    .curve (-80) 0 20.822,   -- right 14.9°
    .tangent 22.050,
    .curve 60 0 20.295,   -- left 19.4°
    .tangent 347.285,
    .curve 80 0 14.821,   -- left 10.6°
    .tangent 47.543,
    .curve (-80) 0 15.167,   -- right 10.9°
    .tangent 1097.237,
    .curve (-250) 5 10.182,   -- right 3.5°
    .tangent 160.972,
    .curve 300 4 9.568,   -- left 2.6°
    .tangent 811.096,
    .curve (-250) 5 10.104,   -- right 3.5°
    .tangent 514.171,
    .curve (-150) 5 11.362,   -- right 6.2°
    .tangent 409.717,
    .curve (-800) 4 10.964,   -- right 1.1°
    .tangent 1988.904,
    .curve 300 5 12.774,   -- left 3.4°
    .tangent 995.493,
    .curve 80 0 15.880,   -- left 11.4°
    .tangent 96.234,
    .curve 100 5 11.060,   -- left 9.2°
    .tangent 238.481,
    .curve (-120) 5 11.632,   -- right 7.9°
    .tangent 29.544,
    .curve (-80) 0 18.830,   -- right 13.5°
    .tangent 49.013,
    .curve (-120) 5 12.490,   -- right 8.4°
    .tangent 286.563,
    .curve 80 0 23.258,   -- left 16.7°
    .tangent 699.840,
    .curve 80 0 16.180,   -- left 11.6°
    .tangent 1449.712,
    .curve (-1000) 3 7.449,   -- right 0.6°
    .tangent 277.093,
    .curve (-35) 0 21.615,   -- right 35.4°
    .tangent 35.193]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Kew Gardens–Union Turnpike" ⟨-73.82846, 40.71493⟩,
  station "Main Street" ⟨-73.81700, 40.71777⟩,
  station "150th Street" ⟨-73.81289, 40.71891⟩,
  station "Parsons Boulevard" ⟨-73.80960, 40.71982⟩,
  station "164th Street" ⟨-73.80451, 40.72146⟩,
  station "170th Street" ⟨-73.79849, 40.72358⟩,
  station "Utopia Parkway" ⟨-73.79178, 40.72585⟩,
  station "182nd Street" ⟨-73.78657, 40.72749⟩,
  station "188th Street" ⟨-73.78147, 40.72917⟩,
  station "195th Street" ⟨-73.77583, 40.73073⟩,
  station "Francis Lewis Boulevard" ⟨-73.77057, 40.73176⟩,
  station "Hollis Court Boulevard" ⟨-73.76375, 40.73292⟩,
  station "211th Street" ⟨-73.75991, 40.73357⟩,
  station "Bell Boulevard" ⟨-73.75528, 40.73436⟩,
  station "220th Place" ⟨-73.75049, 40.73517⟩,
  station "Springfield Boulevard" ⟨-73.74658, 40.73585⟩,
  station "Stronghurst Avenue" ⟨-73.74015, 40.73724⟩,
  station "Winchester Boulevard" ⟨-73.73375, 40.73900⟩,
  station "243rd Street" ⟨-73.72718, 40.74081⟩,
  station "247th Street" ⟨-73.72289, 40.74212⟩,
  station "Little Neck Parkway" ⟨-73.71772, 40.74406⟩,
  station "259th Street" ⟨-73.71281, 40.74667⟩,
  station "266th Street" ⟨-73.70718, 40.74966⟩,
  station "Lakeville Road" ⟨-73.70216, 40.75230⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-union-turnpike"
  output := "streetcar_union_turnpike.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.82874517, 40.71485793⟩   -- the start
  view := "13.3/40.7337/-73.7650"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarUnionTurnpike
