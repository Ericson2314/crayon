import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), the projects under way: the MTA's Second
Avenue Subway Phase 2, the Q from 96th Street north under Second Avenue to 116th Street, then
west under 125th Street to a terminal at Lexington and Park Avenues (the Metro-North and the
4, 5 and 6).

It carries on from the end of the existing tail tracks north of 96th Street (built in the
1970s, in OSM up to 105th Street), up Second Avenue, turns west at 125th Street, and runs under
125th Street past the station to tail tracks under Park Avenue. OSM maps Phase 2 as under
construction (`railway=construction`, `construction:railway=subway`), both tracks, and its
stations; the line is drawn over the mapped tracks, within 4 m of their centreline, and the
overlay removes them. The mapped tracks jog a little east before the corner and turn on a
curve of about 155 m; so does the drawing. They run on west under 125th Street to Malcolm X
Boulevard, where OSM's proposed 125th Street subway carries on; the drawing stops at Park
Avenue, where `crosstown-125th-street` carries on, so the overlay alone removes that stretch
without drawing it. The stations are where OSM has them.

Choices made without asking: side platforms of 183 m (600 ft); 125th Street's tail tracks run
to Park Avenue. -/
namespace SecondAvenuePhase2
open Crayon

def line : Alignment := {
  bufferAtEnd := some false   -- the 125th Street crosstown carries on from here
  heading := some 29   -- north, up Second Avenue
  tracks := 2
  ties := {
    start := [
      (1, { way := 817371315, node := some ⟨-73.9429752, 40.7898539⟩ }),   -- the reference: track 2, the northbound tail track, at its end
      (2, { way := 814296537, reportOnly := true })]                       -- track 1 beside it
  }
  elements := [
    .tangent 1294.327,         -- up Second Avenue: 106th and 116th Streets
    .curve (-500) 40 30.948,   -- right, a little east, as mapped
    .tangent 35.948,
    .curve 155 47 218.570,     -- left, under 125th Street
    .tangent 513.150]          -- 125th Street, and the tail tracks to Park Avenue
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "106th Street" ⟨-73.9416884, 40.7916496⟩,
  station "116th Street" ⟨-73.9373316, 40.7976124⟩,
  station "125th Street" ⟨-73.9381813, 40.8046941⟩]

def crayon : Crayon := {
  dir := "crayons/second-avenue-phase-2"
  output := "second_avenue_phase_2.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.8   -- the tail tracks, as mapped
  origin := ⟨-73.9429752, 40.7898539⟩   -- the start tie node
  view := "14.2/40.797/-73.938"
  level := .tunnel
  -- Phase 2 as OSM maps it, `railway=construction`, both tracks: on from the tail tracks, up
  -- Second Avenue, round the corner and along 125th Street (on to Malcolm X Boulevard)
  replaced := fun _ _ _ => [1563942870, 1563942871, 817371314, 46340127, 1563942872, 1563942873,
    1507096429, 1507096430]
}

end SecondAvenuePhase2
