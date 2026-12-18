import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), first decade: the Second Avenue Subway's
125th Street crosstown, the Q carried on west from Phase 2's terminal at Lexington and Park
Avenues under 125th Street to Broadway (the 1), with stations at Malcolm X Boulevard (the 2
and 3) and St. Nicholas Avenue (the A, B, C and D).

It starts where `second-avenue-phase-2`'s tail tracks end under Park Avenue, on their line
(Phase 2 is a proposal, not in OSM, so the start is free: a point and a bearing), runs
straight under 125th Street to Morningside Avenue, bends right with the street and runs
under it to a terminal at Broadway. Laid out by `crayon plan` along the plan's line; the
stations are the plan's.

Choices made without asking: side platforms of 183 m (600 ft); a curve of 250 m radius at
Morningside Avenue, tight enough to keep it clear of St. Nicholas Avenue's platforms; 150 m
of tail track past Broadway. -/
namespace Crosstown125thStreet
open Crayon

def line : Alignment := {
  bufferAtStart := some false   -- carries on from Second Avenue Phase 2
  start := some ⟨-73.9405729, 40.8056987⟩   -- the end of Phase 2's tail tracks, under Park Avenue
  bearing := 299.2704                        -- along 125th Street, as Phase 2 leaves it
  tracks := 2
  elements := [
    .tangent 1287.416,         -- under 125th Street: Malcolm X Boulevard, St. Nicholas Avenue
    .curve (-250) 40 76.140,   -- right at Morningside Avenue, with the street
    .tangent 583.886]          -- Broadway, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Malcolm X Boulevard" ⟨-73.945354, 40.807727⟩,
  station "St. Nicholas Avenue" ⟨-73.952512, 40.810753⟩,
  station "Broadway" ⟨-73.958148, 40.815497⟩]

def crayon : Crayon := {
  dir := "crayons/crosstown-125th-street"
  output := "crosstown_125th_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.8   -- as Phase 2's
  origin := ⟨-73.9405729, 40.8056987⟩   -- the start
  view := "14.6/40.810/-73.948"
  level := .tunnel
  -- OSM's proposed "125th Street Subway", which this draws
  replaced := fun _ _ _ => [814296536, 817371313]
}

end Crosstown125thStreet
