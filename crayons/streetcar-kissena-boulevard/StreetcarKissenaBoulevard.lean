import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Kissena
Boulevard streetcar, 7.0 km of streetcar, double track on the surface in its own lanes. From
Flushing–Main Street (the 7) down Kissena Boulevard past Queens College and through Pomonok, and
down Parsons Boulevard past Parsons Boulevard on the F to Jamaica Center–Parsons/Archer (the E,
J and Z), where the lines to Laurelton and Rosedale start.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It ends at Jamaica Center, where the drawn line meets the ones down Merrick
Boulevard and Guy R. Brewer Boulevard; they are drawn as separate lines. -/
namespace StreetcarKissenaBoulevard
open Crayon

def line : Alignment := {
  start := some ⟨-73.82961048, 40.75847071⟩   -- Flushing–Main Street
  bearing := 125.0626
  tracks := 2
  elements := [
    .tangent 333.463,
    .curve (-120) 5 12.773,   -- right 8.5°
    .tangent 47.318,
    .curve (-250) 5 12.157,   -- right 3.9°
    .tangent 494.397,
    .curve (-300) 4 10.912,   -- right 2.8°
    .tangent 993.933,
    .curve (-80) 0 41.079,   -- right 29.4°
    .tangent 12.724,
    .curve (-80) 0 21.150,   -- right 15.1°
    .tangent 64.161,
    .curve (-100) 5 10.172,   -- right 8.7°
    .tangent 394.449,
    .curve 200 5 10.808,   -- left 4.5°
    .tangent 83.756,
    .curve 100 5 11.254,   -- left 9.3°
    .tangent 97.560,
    .curve 120 5 11.861,   -- left 8.1°
    .tangent 187.953,
    .curve (-150) 5 12.145,   -- right 6.5°
    .tangent 53.433,
    .curve (-200) 5 10.821,   -- right 4.5°
    .tangent 777.872,
    .curve 120 5 10.675,   -- left 7.5°
    .tangent 38.980,
    .curve 60 0 20.489,   -- left 19.6°
    .tangent 8.737,
    .curve 80 0 30.430,   -- left 21.8°
    .tangent 21.947,
    .curve 80 0 14.741,   -- left 10.6°
    .tangent 307.303,
    .curve (-100) 5 10.107,   -- right 8.7°
    .tangent 33.308,
    .curve (-60) 0 45.521,   -- right 43.5°
    .tangent 190.398,
    .curve 80 0 15.982,   -- left 11.4°
    .tangent 361.292,
    .curve (-300) 5 11.272,   -- right 3.1°
    .tangent 555.261,
    .curve (-300) 4 9.984,   -- right 2.7°
    .tangent 131.292,
    .curve 80 0 19.111,   -- left 13.7°
    .tangent 140.598,
    .curve (-80) 0 18.331,   -- right 13.1°
    .tangent 211.196,
    .curve 60 0 18.323,   -- left 17.5°
    .tangent 180.936,
    .curve 100 14 30.095,   -- left 25.3°
    .tangent 104.565,
    .curve (-80) 0 20.221,   -- right 14.5°
    .tangent 54.301,
    .curve (-80) 0 20.344,   -- right 14.6°
    .tangent 553.728]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Flushing–Main Street" ⟨-73.82937, 40.75834⟩,
  station "Franklin Avenue" ⟨-73.82473, 40.75548⟩,
  station "Elder Avenue" ⟨-73.82192, 40.75317⟩,
  station "Holly Avenue" ⟨-73.81939, 40.75089⟩,
  station "Poplar Avenue" ⟨-73.81538, 40.74723⟩,
  station "Booth Memorial Avenue" ⟨-73.81430, 40.74297⟩,
  station "Horace Harding Expressway" ⟨-73.81512, 40.73929⟩,
  station "Melbourne Avenue" ⟨-73.81490, 40.73378⟩,
  station "71st Avenue" ⟨-73.81512, 40.73041⟩,
  station "73rd Avenue" ⟨-73.81246, 40.72713⟩,
  station "77th Avenue" ⟨-73.81039, 40.72373⟩,
  station "Union Turnpike" ⟨-73.80905, 40.71997⟩,
  station "Grand Central Parkway" ⟨-73.80790, 40.71614⟩,
  station "85th Avenue" ⟨-73.80648, 40.71223⟩,
  station "Hillside Avenue" ⟨-73.80279, 40.70772⟩,
  station "Jamaica Center" ⟨-73.80042, 40.70377⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-kissena-boulevard"
  output := "streetcar_kissena_boulevard.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.82961048, 40.75847071⟩   -- the start
  view := "14.1/40.7310/-73.8150"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarKissenaBoulevard
