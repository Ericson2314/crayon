import Crayon.Spec
/-! The proposal: a flyover at Queens interlocking, Floral Park, where the Hempstead Branch
joins the Main Line. The branch comes in on the south side, so westbound branch trains
cross the Main Line's eastbound tracks at grade. The flyover carries the branch's westbound
track on from its last straight, over the Main Line just east of Floral Park station, along
the north side of the station on its own elevated track, and down onto the Main Line's
northernmost track west of the station.

The rise is on the branch's own track before the crossing; the fall is west of the station,
before the reverse curve onto the north track. -/
namespace QueensFlyover
open Crayon

def flyover : Alignment := {
  heading := some 277   -- west along the branch's straight
  tracks := 1
  ties := {
    start := [
      (1, { way := 127693184, node := some ⟨-73.6963194, 40.7241048⟩ })]   -- branch track 1, on its straight east of the junction
    «end» := [
      (1, { way := 220230012, node := some ⟨-73.7146432, 40.7227454⟩,      -- onto the Main Line's north track, at the way's west end
            tail := true, offset := 10.0 })]                                  -- landing 10 m north of it, past the station, then the reverse curve onto it
  }
  elements := [
    .tangent .fit,             -- on along the branch's straight (fit: length so the curve lands on the line beside the north track)
    .curve 500 60 .fit,        -- left, over the Main Line and onto the line beside it (fit: arc from the bearings)
    .tangent .fit]             -- along the north side of the station and down (fit: length to the tie)
  levels := [
    (⟨-73.6995, 40.7246⟩, .bridge),    -- up onto the structure
    (⟨-73.7100, 40.7239⟩, .surface)]   -- down, west of the station
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/queens-flyover"
  output := "queens_flyover.geojson"
  alignments := [("flyover", flyover)]
  main := "flyover"
  trackSpacing := 4.0
  origin := ⟨-73.6963194, 40.7241048⟩   -- the start tie node
  view := "15.5/40.7245/-73.703"
  replaced
}

end QueensFlyover
