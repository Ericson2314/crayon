import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the
Hudson-Bergen Light Rail to Staten Island, 2.7 km. The Bayonne branch carries on past 8th
Street along its tail track to the west, turns south up onto the Bayonne Bridge, crosses the
Kill van Kull and ends at Port Richmond, over Richmond Terrace.

Laid out by `crayon plan` from the tail track's west end, onto the bridge's axis as OSM maps
its roadway.

Choices made without asking: the tracks run on the bridge's axis (the plan does not say how
the bridge carries them; its 2017 raised deck has room in the middle); the tail track west of
8th Street is single, and the line is double track from there (the second track drawn
beside it); Port Richmond a terminal on the approach viaduct; light-rail platforms of
90 m. -/
namespace HblrStatenIsland
open Crayon

def line : Alignment := {
  heading := some 270   -- west along the tail track (mapped the other way)
  tracks := 2
  ties := {
    start := [(1, { way := 26746211, node := some ⟨-74.1269232, 40.6542155⟩ })]   -- the tail track west of 8th Street
  }
  elements := [
    .tangent 519.027,           -- west along the tail track's line
    .curve 200 40 199.917,      -- left, onto the Bayonne Bridge
    .tangent 1865.286]          -- the bridge; Port Richmond, and the tail tracks
  levels := [(⟨-74.1300, 40.6542⟩, .bridge)]   -- up onto the bridge approach
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.5 },
  { ref := "B", outside := some 2, width := 3.5 }]

def crayon : Crayon := {
  dir := "crayons/hblr-staten-island"
  output := "hblr_staten_island.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations := [{ name := "Port Richmond", on := "line", near := ⟨-74.1430, 40.6380⟩, length := 90,
                 platforms := sides, edgeGap := 1.6 }]
  trackSpacing := 3.9
  origin := ⟨-74.1269232, 40.6542155⟩   -- the start tie node
  view := "14.2/40.646/-74.135"
  level := .surface
  replaced := fun _ _ _ => []
}

end HblrStatenIsland
