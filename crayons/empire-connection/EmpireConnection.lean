import Crayon.Spec
/-! The proposal: replace the single-track Empire Connection tunnel into Penn Station with a
double-track one that leaves the West Side Line where it is already double track (11th
Avenue at 38th Street), swings east under Bella Abzug Park rather than under buildings,
and comes into the north side of the station: the south track onto the northernmost
station track at 9th Avenue, the north track alongside it, merging at 8th Avenue. -/
namespace EmpireConnection
open Crayon

def empire : Alignment := {
  tracks := 2
  ties := {
    start := [
      (1, { way := 532037979, node := some ⟨-73.9979787, 40.7584223⟩ }),   -- the reference: the west track, at the south end of the double track
      (2, { way := 46481750, reportOnly := true })]                         -- the east track (mapped 3.5° off parallel to the west one)
    «end» := [
      (1, { way := 571475110, node := some ⟨-73.9957170, 40.7515352⟩ }),   -- the reference: onto the northernmost station track at 9th Avenue
      (2, { way := 571475110, node := some ⟨-73.9928948, 40.7503400⟩, tail := true })]   -- the north track merges into it at 8th Avenue
  }
  elements := [
    .tangent .fit,             -- on from the double track (fit: length so the curve lands on 9th Avenue)
    .curve 350 80 .fit,        -- the swing east, under the park (fit: arc from the bearings)
    .tangent .fit]             -- along the north side of the station (fit: length to the tie)
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the single-track connection: from the double track's south end, the tunnel round the west
  -- of the yard, into A interlocking at 10th Avenue
  [46109424, 1029412514, 1021569499, 1021569500, 46481749, 1029412515,
   800136742, 800136743, 1453783716, 1453783717, 572230545]

def crayon : Crayon := {
  dir := "crayons/empire-connection"
  output := "empire_connection.geojson"
  alignments := [("empire", empire)]
  main := "empire"
  trackSpacing := 4.30   -- the West Side Line's pair, as mapped
  origin := ⟨-73.9979787, 40.7584223⟩   -- the start tie node
  view := "15.5/40.7545/-73.9965"
  tunnel := true
  replaced
}

end EmpireConnection
