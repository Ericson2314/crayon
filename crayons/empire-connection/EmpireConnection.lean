import Crayon.Spec
/-! The proposal: replace the single-track Empire Connection tunnel into Penn Station with a
double-track one that leaves the West Side Line where it is already double track (11th
Avenue at 38th Street) and swings east under Bella Abzug Park rather than under buildings.
The east track comes in along the north edge of the station throat onto track 10C, the
northernmost, where it begins at 10th Avenue; the west track runs on down 11th Avenue beside
it and comes onto yard lead L3 (the second of the four approach tracks between the West Side
Yard and A interlocking) where that begins at 10th Avenue. -/
namespace EmpireConnection
open Crayon

/-- the east track: into Penn -/
def penn : Alignment := {
  heading := some 220   -- south-south-west off the West Side Line (the way is mapped the other way)
  tracks := 1
  ties := {
    start := [
      (1, { way := 46481750, node := some ⟨-73.9979340, 40.7584026⟩ }),      -- the reference: the east track, at the south end of the double track
      (2, { way := 532037979, reportOnly := true })]                         -- the yard track starts on the west one (mapped 3.5° off parallel)
    «end» := [
      (1, { way := 571475085, node := some ⟨-73.9970405, 40.7527748⟩ })]     -- onto 10C at its west end, 10th Avenue
  }
  elements := [
    .tangent .fit,             -- on from the double track (fit: length so the curve lands on 10C's line)
    .curve 350 80 .fit,        -- the swing east, under the park (fit: arc from the bearings)
    .tangent .fit]             -- along the north edge of the throat (fit: length to the tie)
}

/-- the west track: beside the Penn track off the West Side Line and round the first part of
its swing (so it too is under the park), then its own, shorter swing east onto yard lead L3
a little east of where that begins at 10th Avenue -/
def yard : Alignment := {
  tracks := 1
  divergesFrom := some {
    alignment := "penn"
    near := ⟨-73.9993, 40.7569⟩         -- well into the Penn track's swing (on its straight the divergence
                                        -- and the branch's own straight would be one and the same choice)
    chainage := .fit
    tracks := 1
    side := .right
    reverse := false
    fromStart := true }
  ties := {
    «end» := [
      (2, { way := 572229926, node := some ⟨-73.9986895, 40.7529391⟩ })]     -- L3, 115 m east of its west end at 10th Avenue
  }
  elements := [
    .tangent .fit,             -- straight on through the park while the Penn track swings on (fit: length)
    .curve 240 60 .fit,        -- east onto the lead (fit: arc so the tangent lands on the node)
    .tangent 30]               -- a short tangent onto the existing straight
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the single-track connection: from the double track's south end, the tunnel round the west
  -- of the yard, into A interlocking at 10th Avenue
  [46109424, 1029412514, 1021569499, 1021569500, 46481749, 1029412515,
   800136742, 800136743, 1453783716, 1453783717, 572230545]

/-- 10C's buffer stop (OSM node 5492236477), on the tie node at its west end: the track runs
on now. The map draws it twice, as a point of interest and as a signal. -/
def bufferStop : List (String × List TileId) := [
  ("points_of_interest", [.str "node-5492236477"]),
  ("railway_signals", [.num 5492236477])]

def crayon : Crayon := {
  dir := "crayons/empire-connection"
  output := "empire_connection.geojson"
  alignments := [("penn", penn), ("yard", yard)]
  main := "penn"
  trackSpacing := 4.30   -- the West Side Line's pair, as mapped
  origin := ⟨-73.9979340, 40.7584026⟩   -- the start tie node
  view := "15.5/40.7545/-73.9965"
  level := .tunnel
  replaced
  removesAlso := bufferStop
}

end EmpireConnection
