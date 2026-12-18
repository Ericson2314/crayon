import Crayon.Spec
/-! Commuter rail from Tenafly to Nyack: passenger service back on the Erie's Northern Branch
(the Northern Railroad of New Jersey), north from Tenafly through Cresskill, Demarest, Closter,
Norwood and Northvale, over the state line to Tappan and Sparkill, and down the old Nyack line
through Piermont, Grand View and South Nyack to Nyack. Passenger trains last ran in 1966.

The idea is Alon Levy's, in passing: "The Northern Branch Extension is a Waste" (Pedestrian
Observations, 2016-10-01, pedestrianobservations.com/2016/10/01/the-northern-branch-extension-is-a-waste/)
says the Northern Branch would make a good commuter rail line north to Nyack, a town centre
with a walkable core, at about the stop spacing of the light rail extension NJ Transit
proposes; "Transit Alternatives to the Tappan Zee Widening" (2012) notes the branch, with its
abandoned northern end, reaches Nyack. The rest is drawn here. NJ Transit's own plan, the
Hudson-Bergen Light Rail's Northern Branch extension, runs from Tonnelle Avenue only to
Englewood Hospital, south of this; south of Tenafly the branch stays as it is (CSX freight, or
the light rail if that is built), and the trains run on down it.

It ties onto the end of the Northern Branch track as OSM maps it south of Tenafly's station
(the CSX Northern Running Track, mapped disused north of there), and follows the old right of
way: the running track to Northvale, the Joseph B. Clarke Rail Trail over the state line to
Sparkill, the Erie Rail Trail to Piermont, then north along the hillside above the river to
Nyack. Laid out by `crayon plan` along those OSM ways (within 21 m of them). The rebuilt line
replaces the disused and abandoned ways it runs on (`replaced`).

Choices made without asking: double track all the way (the branch was single), 4 m apart; at
grade, with short bridges where OSM maps them (the creeks at Demarest and the one at
Northvale); the historic station sites, each with two 250 m side platforms on a straight:
Tenafly, Cresskill, Demarest, Closter, Norwood (500 m south of its old site, which is on a
curve), Northvale, Tappan, Sparkill (south of its old site, off the curves either side), Piermont,
Grand View, South Nyack and a terminal at Nyack by Depot Place, with 80 m of tail track; a
250 m curve at Piermont, where the line turns north along the river, as the old line did.

Doubts: north of Piermont the right of way is not in OSM and is drawn by eye along the old
line's course (above Piermont Avenue and River Road, into Nyack west of Franklin Street), so
it is approximate; Tenafly residents fought even the light rail. Only the reference track ties
to the existing single track; the second track starts beside it. -/
namespace TenaflyNyack
open Crayon

def line : Alignment := {
  heading := some 10   -- north up the Northern Branch
  tracks := 2
  ties := {
    start := [
      (1, { way := 1412033587, node := some ⟨-73.9681632, 40.9107186⟩ })]   -- the reference: the Northern Branch's north end of active track at Tenafly
  }
  elements := [
    .tangent 2257.929,          -- Tenafly
    .curve 3000 60 524.245,     -- left 11.2°
    .tangent 2918.504,          -- Cresskill, Demarest
    .curve (-3000) 60 595.405,  -- right 12.5°
    .tangent 2810.399,          -- Closter, Norwood
    .curve (-1500) 60 216.676,  -- right 10.6°
    .tangent 2.463,
    .curve (-2500) 60 227.717,  -- right 6.6°
    .tangent 2176.462,          -- Northvale, over the state line
    .curve (-1200) 60 160.829,  -- right 10.5°
    .tangent 78.083,
    .curve (-800) 60 47.897,    -- right 7.7°
    .tangent 482.182,           -- Tappan
    .curve 600 60 194.598,      -- left 24.3°
    .tangent 544.071,           -- Sparkill
    .curve (-600) 60 254.894,   -- right 30.1°, down the Sparkill Creek valley
    .tangent 415.940,
    .curve 800 60 103.609,      -- left 11.7°
    .tangent 4.243,
    .curve 700 60 129.583,      -- left 15.5°
    .tangent 54.413,
    .curve (-500) 40 207.991,   -- right 28.4°
    .tangent 11.757,
    .curve 250 40 190.018,      -- left 52.7°, north at Piermont
    .tangent 762.738,           -- Piermont
    .curve 3000 60 443.327,     -- left 9.6°
    .tangent 1536.422,          -- Grand View
    .curve 3000 60 290.378,     -- left 6.7°
    .tangent 791.101,           -- South Nyack
    .curve (-3000) 60 189.833,  -- right 4.8°
    .tangent 1010.316]          -- Nyack, and the tail track
  levels := [
    (⟨-73.96310, 40.95458⟩, .bridge),  -- a creek at Demarest
    (⟨-73.96310, 40.95468⟩, .surface),
    (⟨-73.96321, 40.95866⟩, .bridge),  -- the Tenakill
    (⟨-73.96321, 40.95876⟩, .surface),
    (⟨-73.94113, 41.01505⟩, .bridge),  -- at Northvale
    (⟨-73.94120, 41.01495⟩, .surface)]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 250, platforms := sides, edgeGap := 1.6 }

def crayon : Crayon := {
  dir := "crayons/tenafly-nyack"
  output := "tenafly_nyack.geojson"
  alignments := [("line", line)]
  main := "line"
  stations := [
    stop "Tenafly" ⟨-73.9646, 40.9254⟩,
    stop "Cresskill" ⟨-73.96274, 40.9418⟩,
    stop "Demarest" ⟨-73.96298, 40.9570⟩,
    stop "Closter" ⟨-73.96147, 40.9718⟩,
    stop "Norwood" ⟨-73.95674, 40.9890⟩,
    stop "Northvale" ⟨-73.94742, 41.0060⟩,
    stop "Tappan" ⟨-73.93394, 41.02174⟩,
    stop "Sparkill" ⟨-73.92844, 41.02775⟩,
    stop "Piermont" ⟨-73.91281, 41.0460⟩,
    stop "Grand View" ⟨-73.9143, 41.0610⟩,
    stop "South Nyack" ⟨-73.91788, 41.07536⟩,
    stop "Nyack" ⟨-73.92143, 41.0880⟩]
  trackSpacing := 4.0
  origin := ⟨-73.9681632, 40.9107186⟩   -- the start tie node
  view := "12/41.00/-73.94"
  level := .surface
  replaced := fun _ _ _ => [
    95469018, 911372463, 911372462, 909783942, 909783943,   -- the Northern Running Track, disused, Tenafly to Norwood
    95579503, 265141076, 265141071, 32074126,               -- abandoned, to the state line
    105426886, 846527906, 1500051358,                       -- the Joseph B. Clarke Rail Trail
    702634890, 24173054,                                    -- the Erie Rail Trail to Piermont
    94995804]                                               -- at Nyack
}

end TenaflyNyack
