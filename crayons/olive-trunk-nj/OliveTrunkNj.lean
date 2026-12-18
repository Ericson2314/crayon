import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the New
Jersey end of the Northern Boulevard–50th Street trunk line. Under the Hudson from 50th
Street (the `northern-boulevard-50th` crayon) the trunk takes over the Hudson-Bergen Light
Rail's tunnel from Port Imperial under Weehawken to Bergenline Avenue and Tonnelle Avenue
(existing track, not drawn here). From the end of the light rail's tracks at Tonnelle Avenue
it carries on elevated: west across the rail yards and Route 3 to Harmon Meadow, north
through Secaucus (Front Street) to the Meadowlands station, and then in long straights up
the line of the old Erie Main Line through East Rutherford, Carlstadt, Wood-Ridge and
Wallington, across the Passaic into Passaic, and up through Clifton to Paterson station.

Laid out by `crayon plan` along straights through the map's stations (the map's line is
nearly straight from the Meadowlands to Paterson; its stations are placed from the map,
georeferenced by hand, to within about 150 m).

Choices made without asking: the stations' names and exact places (the map does not label
new stations); of the map's three stops between Tonnelle Avenue and the Meadowlands, the
middle one (Paterson Plank Road at County Avenue) is left out, as it falls on the curve north
into Secaucus; the whole line is drawn elevated from Tonnelle Avenue (the plan has 20 of its
25 km elevated); side platforms of 183 m; Paterson a terminal beside the George Washington
Bridge line's, east of the Main Line. -/
namespace OliveTrunkNj
open Crayon

def line : Alignment := {
  heading := some 326   -- north-west off the end of the light rail
  tracks := 2
  ties := {
    start := [
      (1, { way := 95348711, node := some ⟨-74.0307843, 40.7868716⟩ }),   -- the reference: the light rail's east track at Tonnelle Avenue
      (2, { way := 747847233, reportOnly := true })]                     -- its west track beside it
  }
  elements := [
    .tangent 72.661,
    .curve 1000 20 0.936,       -- the light rail's slight bend
    .tangent 44.822,
    .curve 200 40 179.141,      -- left, west over the rail yards
    .tangent 1528.833,          -- Harmon Meadow
    .curve (-250) 40 268.982,   -- right, north into Secaucus
    .tangent 4833.714,          -- Secaucus, Meadowlands
    .curve 600 60 166.556,      -- left, onto the Erie's line
    .tangent 4043.595,          -- East Rutherford, Carlstadt, Wood-Ridge, Wallington
    .curve (-600) 60 120.794,   -- right, across the Passaic
    .tangent 7418.536]          -- Passaic, Clifton, Paterson, and the tail tracks
  levels := [(⟨-74.0322, 40.7884⟩, .bridge)]   -- up off the light rail's tracks
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6, groupedWith }

def stations : List Station := [
  station "Harmon Meadow" ⟨-74.0470, 40.7878⟩,
  station "Secaucus–Front Street" ⟨-74.0590, 40.7935⟩,
  station "Meadowlands" ⟨-74.0718, 40.8130⟩,
  station "East Rutherford" ⟨-74.0883, 40.8329⟩,
  station "Carlstadt–Hackensack Street" ⟨-74.0935, 40.8359⟩,
  station "Wood-Ridge" ⟨-74.1034, 40.8425⟩,
  station "Wallington" ⟨-74.1153, 40.8513⟩,
  station "Passaic–State Street" ⟨-74.1242, 40.8598⟩,
  station "Passaic–Main Avenue" ⟨-74.1304, 40.8681⟩,
  station "Lakeview Avenue" ⟨-74.1374, 40.8796⟩,
  station "Piaget Avenue" ⟨-74.1446, 40.8877⟩,
  station "Clifton–Getty Avenue" ⟨-74.1509, 40.8961⟩,
  station "Crooks Avenue" ⟨-74.1607, 40.9075⟩,
  station "Paterson" ⟨-74.1652, 40.9120⟩ [⟨-74.1665, 40.9150⟩]]   -- with the GWB line's

def crayon : Crayon := {
  dir := "crayons/olive-trunk-nj"
  output := "olive_trunk_nj.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.0307843, 40.7868716⟩   -- the start tie node
  view := "12.2/40.85/-74.09"
  level := .surface
  replaced := fun _ _ _ => []
}

end OliveTrunkNj
