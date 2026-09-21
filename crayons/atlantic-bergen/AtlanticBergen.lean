import Crayon.Spec
/-! The proposal: a regional through-line from Atlantic Terminal in Brooklyn under the East
River to a new Financial District stop in Manhattan, under the Hudson to Jersey City, up
through Bergen Hill in the reopened Bergen Arches (the Erie cut), and onto the NJ Transit
Main Line at West End, where the Main and Bergen County lines run north to Secaucus.

The route is laid out by tangent points, with the last straight and curve solved by the
fit onto the Main Line. In tunnel from the terminal to the east end of the cut, then in the
open. Choices made without asking: the Financial District stop is under the South Street
side of the district at about Old Slip; the Hudson crossing runs from there to Exchange
Place; the Main Line is joined on its eastern pair, tracks 3 and 1. -/
namespace AtlanticBergen
open Crayon

def link : Alignment := {
  heading := some 318   -- west-north-west out of the terminal, on the platform tracks' line
  tracks := 2
  ties := {
    start := [
      (1, { way := 295106237, node := some ⟨-73.977273, 40.684727⟩ }),   -- the reference: Atlantic Terminal track 2's west end
      (2, { way := 295106238, reportOnly := true })]                      -- track 3 beside it (3.8 m here; the pair widens to the Main Line's 4.82 m)
    «end» := [
      (1, { way := 220548474, node := some ⟨-74.0681759, 40.7459045⟩ }),   -- onto Main Line track 3 at West End
      (2, { way := 220548475 })]                                            -- Main Line track 1 beside it
  }
  elements := [
    .tangent 246.955,           -- out of the terminal
    .curve 600 60 182.724,      -- left onto Atlantic Avenue's line
    .tangent 1377.642,          -- under Atlantic Avenue to the waterfront
    .curve (-600) 60 271.941,   -- right, under the East River
    .tangent 1117.883,          -- into Manhattan; the Financial District stop
    .curve 600 60 168.262,      -- left, towards the Hudson
    .tangent 2314.324,          -- under the Hudson to Exchange Place
    .curve (-600) 60 8.619,     -- a nudge right at Exchange Place
    .tangent 2086.570,          -- across Jersey City to the foot of Bergen Hill
    .curve (-600) 60 11.289,    -- a nudge right onto the cut's line
    .tangent .fit,              -- through the Bergen Arches (fit: length so the curve lands on the Main Line)
    .curve (-500) 60 .fit,      -- right onto the Main Line (fit: arc from the bearings)
    .tangent .fit]              -- onto the Main Line (fit: length to the tie)
  levels := [(⟨-74.052656, 40.731203⟩, .surface)]   -- out of tunnel at the east end of the cut
}

def station : Station := {
  name := "Financial District"
  on := "link"
  near := ⟨-74.0062, 40.7024⟩   -- under South Street at Old Slip
  length := 250
  platforms := [
    { ref := "A", outside := some 1, width := 5.0 },
    { ref := "B", outside := some 2, width := 5.0 }]
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/atlantic-bergen"
  output := "atlantic_bergen.geojson"
  alignments := [("link", link)]
  main := "link"
  station := some station
  trackSpacing := 4.82   -- Main Line tracks 3 to 1 at the tie, as mapped
  origin := ⟨-73.977273, 40.684727⟩   -- the start tie node
  view := "12.3/40.715/-74.02"
  level := .tunnel
  replaced
}

end AtlanticBergen
