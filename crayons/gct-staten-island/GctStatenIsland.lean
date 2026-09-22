import Crayon.Spec
/-! The proposal: the Grand Central–Lower Manhattan–Staten Island link of the through-running
plan. From the south end of Grand Central's lower level (tracks 111 and 110, beside the pair
the Penn Station link comes into) a tunnel runs south under Park Avenue South to Union
Square, on under lower Manhattan to Fulton St–WTC, and under the Upper Bay to St. George,
where it comes into the Staten Island Railway terminal from the harbour side onto its tracks
2 and 1, so trains carry on down the island.

Nearly a straight line: the terminal tracks, Park Avenue South, and the bearing from Fulton
Street to St. George are all within 7° of one another. Choices made without asking: the
Union Square stop is under Park Avenue South at 17th Street, Fulton St–WTC is the same stop
as the Brooklyn–Hudson County link's (which crosses below); the pair narrows from the
terminal's spacing to Grand Central's. -/
namespace GctStatenIsland
open Crayon

def link : Alignment := {
  heading := some 209   -- south-south-west out of the lower level (the ways are mapped the other way)
  tracks := 2
  ties := {
    start := [
      (1, { way := 759944986, node := some ⟨-73.977117, 40.753131⟩ }),   -- the reference: lower-level track 111's south end
      (2, { way := 759944987, reportOnly := true })]                      -- track 110 beside it, to the left
    «end» := [
      (1, { way := 796577956, node := some ⟨-74.073172, 40.64385⟩ }),    -- onto Staten Island Railway track 2 at its harbour end
      (2, { way := 450261806, reportOnly := true })]                      -- track 1 beside it (5.8 m away at the terminal, an island between)
  }
  elements := [
    .tangent 1409.953,          -- south under Park Avenue
    .curve (-1500) 60 47.338,   -- a nudge right onto Park Avenue South's line
    .tangent .fit,              -- under Park Avenue South and lower Manhattan; Union Square, Fulton St–WTC (fit: length so the curve lands on the terminal's line)
    .curve (-1500) 60 .fit,     -- a nudge right onto the terminal's line, under the bay (fit: arc from the bearings)
    .tangent .fit]              -- under the Upper Bay into St. George (fit: length to the tie)
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 5.0 },
  { ref := "B", outside := some 2, width := 5.0 }]

def unionSquare : Station := {
  name := "Union Square"
  on := "link"
  near := ⟨-73.9905, 40.7357⟩   -- under Park Avenue South at 17th Street
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def fultonStWtc : Station := {
  name := "Fulton St–WTC"
  on := "link"
  near := ⟨-74.0105, 40.7111⟩   -- between Fulton Center and the World Trade Center
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/gct-staten-island"
  output := "gct_staten_island.geojson"
  alignments := [("link", link)]
  main := "link"
  stations := [unionSquare, fultonStWtc]
  trackSpacing := 3.88   -- lower-level tracks 111 and 110, as mapped
  origin := ⟨-73.977117, 40.753131⟩   -- the start tie node
  view := "12.2/40.70/-74.02"
  level := .tunnel
  replaced
}

end GctStatenIsland
