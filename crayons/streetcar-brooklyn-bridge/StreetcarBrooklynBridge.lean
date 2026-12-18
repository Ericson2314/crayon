import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its
278 km of streetcars in dedicated lanes, the trunk over the Brooklyn Bridge, "an elevated
version of the branched subway-surface lines of Boston, Philadelphia, San Francisco, and most
German cities": the streetcars share the bridge's grade separation into Manhattan. This is
the trunk: from an elevated terminal at Park Row, by Brooklyn Bridge–City Hall (the 4, 5 and
6, and the J and Z at Chambers Street), down the middle of the bridge (the inner lanes, where
the el and the trolleys ran) to the foot of its Brooklyn ramps at Cadman Plaza, where the
Brooklyn branches part.

Drawn along the middle of OSM's two roadways (each 16–17 m from the other across the main
span), one straight from Park Row to the Brooklyn approach and a flat curve onto the ramp.

Choices made without asking: a stub terminal on the Manhattan ramp, elevated, by Park Row,
like the old Park Row terminal of the bridge's trains and trolleys (the map ends the line at
the City Hall station), with buffer stops; the line ends without buffer stops at the foot of
the Brooklyn ramps, for the Brooklyn branches to carry on from. -/
namespace StreetcarBrooklynBridge
open Crayon

def line : Alignment := {
  start := some ⟨-74.00409, 40.71184⟩   -- the terminal by Park Row and Centre Street
  bearing := 136.1549
  tracks := 2
  bufferAtEnd := some false   -- the Brooklyn branches carry on
  elements := [
    .tangent 1639.360,          -- Park Row, the Manhattan approach, the main span and the Brooklyn approach
    .curve 300 6 6.716,         -- left, down the Brooklyn ramp
    .tangent 97.779]            -- to its foot at Cadman Plaza
  levels := [(⟨-73.99050, 40.70100⟩, .surface)]   -- the foot of the Brooklyn ramp
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stations : List Station := [
  { name := "Park Row", on := "line", near := ⟨-74.00375, 40.71157⟩, length := 40,
    platforms := sides, edgeGap := 1.4 }]

def crayon : Crayon := {
  dir := "crayons/streetcar-brooklyn-bridge"
  output := "streetcar_brooklyn_bridge.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-74.00409, 40.71184⟩   -- the start
  view := "15/40.7062/-73.9968"
  level := .bridge
  replaced := fun _ _ _ => []
}

end StreetcarBrooklynBridge
