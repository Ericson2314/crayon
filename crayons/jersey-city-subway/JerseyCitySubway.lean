import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Jersey
City subway. The 7, which in the plan takes over PATH from Hoboken through Newport, carries
on south past Exchange Place and west under Grand Street (Marin Boulevard, Jersey Avenue) to
Liberty State Park, where it joins the Hudson-Bergen Light Rail's tracks towards its West
Side Avenue and Bayonne branches.

This is Alon's own version, kept in `assume-normal-costs`. The revised plan, in
`seven-perth-amboy-flushing`, has PATH from Hoboken to Exchange Place as the 6's (`six-path`)
and the 7 instead down the light rail's route from Hoboken in tunnel (`seven-hoboken`), onto
the same light rail tracks north of Liberty State Park.

The new tracks leave PATH's Newport–Exchange Place tracks where they are still straight under
Washington Boulevard, before PATH curves east into Exchange Place, carry straight on south
beneath them, turn west at Washington Street under Grand Street, and come round south onto
the light rail's straight north of Liberty State Park station. Laid out by `crayon plan` along
a line drawn from the plan's map.

Choices made without asking: the stations' names (the map does not label new stations); side
platforms of 171 m, an 11-car 7 train; no stop of its own at Exchange Place (the map's dot
there is PATH's station, which the line passes 300 m west of: the transfer is PATH's own,
at Newport); how the subway and the light rail share the tracks south of Liberty State Park
(the map leaves it open) is not drawn. -/
namespace JerseyCitySubway
open Crayon

def line : Alignment := {
  heading := some 188   -- south under Washington Boulevard
  tracks := 2
  ties := {
    start := [
      (1, { way := 46340184, node := some ⟨-74.0362954, 40.7225178⟩ }),   -- the reference: PATH track F (southbound), south of Newport
      (2, { way := 802633292, reportOnly := true })]                      -- track E beside it
    «end» := [
      (1, { way := 888316577, node := some ⟨-74.0548192, 40.711921⟩ }),   -- onto the light rail's southbound track north of Liberty State Park
      (2, { way := 888316578, reportOnly := true })]                      -- and its northbound one
  }
  elements := [
    .tangent 278.660,
    .curve 150 1 0.046,         -- a nudge onto the straight south, off PATH
    .tangent 357.498,           -- south, beneath PATH's curve into Exchange Place
    .curve (-150) 40 197.940,   -- right, under Grand Street at Washington Street
    .tangent .fit,              -- under Grand Street: Marin Boulevard, Jersey Avenue (fit: length so the curve lands on the light rail)
    .curve 150 40 .fit,         -- left, south onto the light rail (fit: arc from the bearings)
    .tangent .fit]              -- onto its tracks (fit: length to the tie)
  levels := [(⟨-74.05545, 40.71430⟩, .surface)]   -- up beside the light rail's curve, north of Liberty State Park
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 171, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Marin Boulevard" ⟨-74.0427, 40.7159⟩,
  station "Jersey Avenue" ⟨-74.0480, 40.7165⟩]

def crayon : Crayon := {
  dir := "crayons/jersey-city-subway"
  output := "jersey_city_subway.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.0362954, 40.7225178⟩   -- the start tie node
  view := "14.6/40.716/-74.046"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end JerseyCitySubway
