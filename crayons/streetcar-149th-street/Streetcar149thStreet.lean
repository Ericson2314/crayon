import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the 149th Street
crosstown. From Riverside Drive along West 145th Street in Manhattan over the 145th Street
Bridge and along East 149th Street by the Concourse and the Hub to the 6.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends. -/
namespace Streetcar149thStreet
open Crayon

def line : Alignment := {
  start := some ⟨-73.950392, 40.826417⟩   -- West 145th Street at Riverside Drive
  bearing := 119.5461
  tracks := 2
  levels := [(⟨-73.934605, 40.819759⟩, .bridge), (⟨-73.931671, 40.819447⟩, .surface)]
  elements := [
    .tangent 15.032,
    .curve 60 0 0.495,   -- left 0.5°
    .tangent 1530.833,
    .curve 100 10 19.203,   -- left 16.7°
    .tangent 0.647,
    .curve 150 10 21.477,   -- left 12.0°
    .tangent 64.740,
    .curve (-500) 10 57.859,   -- right 7.8°
    .tangent 129.928,
    .curve (-500) 10 84.208,   -- right 10.8°
    .tangent 942.283,
    .curve (-500) 10 80.487,   -- right 10.4°
    .tangent 204.331,
    .curve 500 10 39.686,   -- left 5.7°
    .tangent 278.774,
    .curve 500 10 61.449,   -- left 8.2°
    .tangent 541.632]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Amsterdam Avenue" ⟨-73.94760, 40.82524⟩,
  stop "Frederick Douglass Boulevard" ⟨-73.94192, 40.82284⟩,
  stop "Malcolm X Boulevard" ⟨-73.93625, 40.82045⟩,
  stop "Walton Avenue" ⟨-73.92826, 40.81886⟩,
  stop "Morris Avenue" ⟨-73.92276, 40.81740⟩,
  stop "Bergen Avenue" ⟨-73.91677, 40.81570⟩,
  stop "Saint Ann's Avenue" ⟨-73.91296, 40.81428⟩,
  stop "Union Avenue" ⟨-73.90542, 40.81248⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-149th-street"
  output := "streetcar_149th_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.950392, 40.826417⟩   -- the start
  view := "14/40.818/-73.92"
  level := .surface
  replaced := fun _ _ _ => []
}

end Streetcar149thStreet
