import Crayon.Spec
/-! The proposal: a flyover at Hunter interlocking in Newark, where the Raritan Valley Line
comes onto the Northeast Corridor. Today the connection (track 7) joins the corridor's
north-westernmost track, 5, and trains for New York cross the other tracks at grade. The
flyover carries the connection on from its last straight, over tracks 5, 4 and 3, and
round onto track 2 on the New York-bound side.

The rise is on the connection's own track before the crossing, the fall on the curve and
the run onto track 2; only the crossing itself is drawn as bridge. -/
namespace HunterFlyover
open Crayon

def flyover : Alignment := {
  heading := some 66   -- north-east up the connection (the way is mapped the other way)
  tracks := 1
  ties := {
    start := [
      (1, { way := 95722237, node := some ⟨-74.1888794, 40.7120298⟩ })]   -- the connection's straight, south-west of the junction
    «end» := [
      (1, { way := 337461400, node := some ⟨-74.1833656, 40.7160167⟩ })]   -- onto Northeast Corridor track 2
  }
  elements := [
    .tangent .fit,             -- on up the connection's straight and over the corridor (fit: length so the curve lands on track 2's line)
    .curve 450 80 .fit,        -- left onto the corridor's line (fit: arc from the bearings)
    .tangent .fit]             -- onto track 2 (fit: length to the tie)
  levels := [
    (⟨-74.1872, 40.7128⟩, .bridge),    -- up onto the structure
    (⟨-74.1845, 40.7148⟩, .surface)]   -- down, past track 3
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/hunter-flyover"
  output := "hunter_flyover.geojson"
  alignments := [("flyover", flyover)]
  main := "flyover"
  trackSpacing := 4.0
  origin := ⟨-74.1888794, 40.7120298⟩   -- the start tie node
  view := "16.2/40.7142/-74.1855"
  replaced
}

end HunterFlyover
