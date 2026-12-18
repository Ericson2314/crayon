import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), second decade: the Second Avenue Subway
Phase 3, south from the 63rd Street lines under Second Avenue to Houston Street, with stations
at 55th Street, 42nd Street–United Nations, 34th Street, 23rd Street, 14th Street (the L) and
Houston Street (the F).

The trunk carries straight on south from Phase 1's tracks where they curve west into the 63rd
Street Line at 63rd Street (the bellmouth built for it), and runs dead straight under Second
Avenue to Houston Street; the plan's line is within 2 m of it all the way. A connection, as
the plan draws it, brings the IND 63rd Street Line (the F's tunnel from Queens) onto it: it
leaves the line's tracks east of Second Avenue, turns south on a tight curve under 62nd
Street and joins the trunk at 60th Street. Both laid out by `crayon plan`; the stations are
the plan's.

Choices made without asking: side platforms of 183 m (600 ft); the connection's curve at 150
m radius, the tightest the subway takes, to join before 59th Street; the connection drawn as
its own pair of tracks that run onto the trunk's (the junction itself is not modelled); 150 m
of track past Houston Street, where `second-avenue-phase-4` carries on south. The IND 63rd
Street Line's two tracks are mapped one above the other, so the connection ties to one and
only reports the other. -/
namespace SecondAvenuePhase3
open Crayon

def line : Alignment := {
  bufferAtEnd := some false   -- Phase 4 carries on from here
  heading := some 208   -- south, down Second Avenue
  tracks := 2
  ties := {
    start := [
      (1, { way := 817371318, node := some ⟨-73.9614595, 40.764618⟩ }),   -- the reference: track 1, southbound, where it curves into the 63rd Street Line
      (2, { way := 817371317, reportOnly := true })]                       -- track 2 beside it
  }
  elements := [
    .tangent 5306.801]          -- under Second Avenue to Houston Street
}

/-- the connection from the IND 63rd Street Line, west then south onto the trunk -/
def connection : Alignment := {
  bufferAtEnd := some false   -- it runs on into the trunk
  heading := some 299   -- west along the 63rd Street Line
  tracks := 2
  ties := {
    start := [
      (1, { way := 818927672, node := some ⟨-73.959459, 40.7618049⟩ }),   -- the reference: track 2, east of Second Avenue
      (2, { way := 797157469, reportOnly := true })]                      -- track 1, mapped on top of it
  }
  elements := [
    .tangent 124.503,
    .curve 150 40 196.297,      -- left under 62nd Street, onto Second Avenue
    .tangent 126.741]           -- onto the trunk at 60th Street
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "55th Street" ⟨-73.966235, 40.758018⟩,
  station "42nd Street–United Nations" ⟨-73.971532, 40.750796⟩,
  station "34th Street" ⟨-73.975942, 40.744741⟩,
  station "23rd Street" ⟨-73.980940, 40.737896⟩,
  station "14th Street" ⟨-73.984963, 40.732376⟩,
  station "Houston Street" ⟨-73.990929, 40.724221⟩]

def crayon : Crayon := {
  dir := "crayons/second-avenue-phase-3"
  output := "second_avenue_phase_3.geojson"
  alignments := [("line", line), ("connection", connection)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9   -- Phase 1's, as mapped
  origin := ⟨-73.9614595, 40.764618⟩   -- the start tie node
  view := "13.6/40.744/-73.976"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end SecondAvenuePhase3
