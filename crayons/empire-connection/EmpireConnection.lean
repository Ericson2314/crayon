import Crayon.Spec
/-! The proposal: replace the single-track Empire Connection tunnel into Penn Station with a
double-track one that leaves the West Side Line where it is already double track (11th
Avenue at 38th Street) and swings east under Bella Abzug Park rather than under buildings.
The east track comes into the north side of the station onto its northernmost track (10C)
at 9th Avenue; the west track diverges south of the divergence and curves west onto one of
the West Side Yard's middle approach tracks at 11th Avenue. -/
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
      (1, { way := 571475110, node := some ⟨-73.9957170, 40.7515352⟩ })]     -- onto the northernmost station track at 9th Avenue
  }
  elements := [
    .tangent .fit,             -- on from the double track (fit: length so the curve lands on 9th Avenue)
    .curve 350 80 .fit,        -- the swing east, under the park (fit: arc from the bearings)
    .tangent .fit]             -- along the north side of the station (fit: length to the tie)
}

/-- the west track: beside the Penn track off the West Side Line, then a tight swing east onto
the middle West Side Yard lead where it reaches 10th Avenue (the leads are almost straight
ahead of the West Side Line, so only a yard-speed radius gets round onto them) -/
def yard : Alignment := {
  tracks := 1
  divergesFrom := some {
    alignment := "penn"
    near := ⟨-73.9979340, 40.7584026⟩   -- at the start
    chainage := .fit
    tracks := 1
    side := .right
    reverse := false
    fromStart := true }
  ties := {
    «end» := [
      (2, { way := 57986425, node := some ⟨-74.0009698, 40.7536923⟩ })]      -- the middle yard lead's east end, at 10th Avenue
  }
  elements := [
    .tangent 375,              -- straight on down 11th Avenue while the Penn track swings away
    .curve 110 40 .fit,        -- east onto the yard lead (fit: radius and arc so the tangent lands on the node)
    .tangent 30]               -- a short tangent onto the existing straight
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the single-track connection: from the double track's south end, the tunnel round the west
  -- of the yard, into A interlocking at 10th Avenue
  [46109424, 1029412514, 1021569499, 1021569500, 46481749, 1029412515,
   800136742, 800136743, 1453783716, 1453783717, 572230545]

def crayon : Crayon := {
  dir := "crayons/empire-connection"
  output := "empire_connection.geojson"
  alignments := [("penn", penn), ("yard", yard)]
  main := "penn"
  trackSpacing := 4.30   -- the West Side Line's pair, as mapped
  origin := ⟨-73.9979340, 40.7584026⟩   -- the start tie node
  view := "15.5/40.7545/-73.9965"
  tunnel := true
  replaced
}

end EmpireConnection
