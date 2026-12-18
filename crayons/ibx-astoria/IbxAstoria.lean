import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), fourth decade: the IBX-Astoria Extension,
the Interborough Express carried on north from Roosevelt Avenue up the CSX Fremont Secondary
and the New York Connecting Railroad's corridor to Astoria, then west to the N and W at
31st Street–Astoria Boulevard. Three stations: Northern Boulevard, Steinway, 31st Street–Astoria
Boulevard.

It continues `ibx`, which is itself a proposal, so it starts free where that crayon ends, on its
bearing. Laid out by `crayon plan` like the IBX, along the freight track (the Fremont
Secondary, then the westernmost Connecting Railroad track) shifted 7 m to its left, west of it,
so the line stays on the IBX's side of the Fremont Secondary; then one curve west off the
corridor and a straight to 31st Street. Within 10 m of that line. The Hell Gate line (Amtrak's
Connecting Railroad from Sunnyside) joins the corridor from the west north of Northern
Boulevard, so the line goes into tunnel before it and passes under it.

Choices made without asking: the IBX's 120 m side platforms and 4 m track spacing; the line at
the corridor's level through Northern Boulevard and in tunnel from north of it, under the Hell
Gate line, along the corridor's west side to Steinway and under Astoria Boulevard to 31st
Street (the plan does not say); the stations moved off curves onto the nearest straights: Northern Boulevard 100 m
south of the plan's point, Steinway 160 m south-east, on the corridor before the curve (the
plan's point is in it); about 60 m of tail track past 31st Street. -/
namespace IbxAstoria
open Crayon

def line : Alignment := {
  bufferAtStart := some false   -- carries on from the IBX
  start := some ⟨-73.89486676, 40.7470772⟩   -- where `ibx` ends, north of Roosevelt Avenue
  bearing := 335.3                              -- `ibx`'s end bearing
  tracks := 2
  elements := [
    .tangent 615.258,           -- up the Fremont Secondary, west of it
    .curve 300 19 0.000,        -- left 3.7°
    .tangent 223.408,           -- Northern Boulevard
    .curve (-300) 16 0.000,     -- right 3.1°
    .tangent 1183.868,
    .curve 300 40 55.914,       -- left 18.3°, beside the Connecting Railroad
    .tangent 506.228,           -- Steinway
    .curve 300 40 112.638,      -- left 29.2°, off the corridor to the west
    .tangent 615.216]           -- under Astoria Boulevard to 31st Street
  levels := [
    (⟨-73.90120, 40.75720⟩, .tunnel)]   -- into tunnel north of Northern Boulevard, to pass under the Hell Gate line where it joins
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 120, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Northern Boulevard" ⟨-73.89874, 40.75328⟩,   -- the plan's point is on a bend
  station "Steinway" ⟨-73.91020, 40.76750⟩,             -- before the curve west
  station "31st Street–Astoria Boulevard" ⟨-73.917716, 40.770443⟩]

def crayon : Crayon := {
  dir := "crayons/ibx-astoria"
  output := "ibx_astoria.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.0
  origin := ⟨-73.89486676, 40.7470772⟩   -- the start
  view := "14.2/40.759/-73.905"
  level := .surface
  replaced := fun _ _ _ => []
}

end IbxAstoria
