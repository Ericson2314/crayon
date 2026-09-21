import Crayon.Spec
/-! The proposal: a flyover at Shell interlocking in New Rochelle, where the Hell Gate line
to Penn Station leaves the New Haven Line. Today the connection leaves track 2 west of the
station and crosses tracks 1 and 3 at grade. The flyover leaves track 2 at the west end of
the station, swings south over tracks 1 and 3, and comes down onto the Hell Gate line's
track 1 where the connection has straightened out.

The first curve is the rise, the crossing of tracks 1 and 3 is drawn as bridge, and the
fall is on the curve down onto the Hell Gate line. -/
namespace ShellFlyover
open Crayon

def flyover : Alignment := {
  heading := some 210   -- south-west out of the station along track 2
  tracks := 1
  ties := {
    start := [
      (1, { way := 340723781, node := some ⟨-73.7848110, 40.9102128⟩ })]   -- track 2 at the west end of the station
    «end» := [
      (1, { way := 1392239098, node := some ⟨-73.7927147, 40.9030088⟩ })]   -- onto Hell Gate line track 1, on its straight
  }
  elements := [
    .tangent 40,               -- off track 2
    .curve (-700) 60 245,      -- right with track 2's curve, rising, and away over tracks 1 and 3
    .tangent .fit,             -- across (fit: length so the curve lands on the Hell Gate line)
    .curve 500 60 .fit,        -- left onto the Hell Gate line (fit: arc from the bearings)
    .tangent .fit]             -- down onto track 1 (fit: length to the tie)
  levels := [
    (⟨-73.7862, 40.9088⟩, .bridge),    -- up, over tracks 1 and 3
    (⟨-73.7912, 40.9052⟩, .surface)]   -- down onto the Hell Gate line
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/shell-flyover"
  output := "shell_flyover.geojson"
  alignments := [("flyover", flyover)]
  main := "flyover"
  trackSpacing := 4.0
  origin := ⟨-73.7848110, 40.9102128⟩   -- the start tie node
  view := "16.2/40.908/-73.788"
  replaced
}

end ShellFlyover
