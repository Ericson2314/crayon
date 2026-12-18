import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), the projects under way: the MTA's Second
Avenue Subway Phase 2, the Q from 96th Street north under Second Avenue to 116th Street, then
west under 125th Street to a terminal at Lexington and Park Avenues (the Metro-North and the
4, 5 and 6).

It carries on from the end of the existing tail tracks north of 96th Street (built in the
1970s, in OSM up to 105th Street), straight up Second Avenue, turns west at 125th Street on
a tight curve, as the MTA's design does, and runs under 125th Street past the station to tail
tracks under Park Avenue. Laid out by `crayon plan` along Second Avenue and 125th Street;
the plan's drawn line swings east and loops back at the turn, which real track cannot, so the
corner is the streets' own. The stations are the plan's.

Choices made without asking: side platforms of 183 m (600 ft); 106th Street centred 120 m
north of the existing tail tracks' end (the plan's point is 87 m from it, which would put the
platform over the old tunnel's end); 125th Street's tail tracks run to Park Avenue, where
`crosstown-125th-street` carries on west. -/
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
    .tangent 1458.169,         -- up Second Avenue: 106th and 116th Streets
    .curve 160 40 210.418,     -- left, under 125th Street
    .tangent 495.065]          -- 125th Street, and the tail tracks to Park Avenue
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "106th Street" ⟨-73.942340, 40.790790⟩,
  station "116th Street" ⟨-73.937783, 40.797015⟩,
  station "125th Street" ⟨-73.937934, 40.804577⟩]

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
  replaced := fun _ _ _ => []
}

end SecondAvenuePhase2
