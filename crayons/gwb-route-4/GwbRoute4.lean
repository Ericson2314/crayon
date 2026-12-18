import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the George
Washington Bridge–Route 4 line, 24 km (17 km elevated) from Washington Heights to Paterson.
The C's tracks, which end at 168th Street, carry on north under Fort Washington Avenue (the
174th Street yard tracks) and turn west to come out onto the George Washington Bridge, cross
it to Fort Lee, and run elevated up Route 4 through Englewood, Teaneck, Hackensack (New
Bridge Landing), Paramus (Garden State Plaza), Rochelle Park, Saddle Brook and Elmwood Park,
then along Broadway in Paterson to a terminal beside the Main Line at Paterson station.

Laid out by `crayon plan` along Route 4 as OSM maps it (the line keeps within about 35 m of
the road, cutting its wiggles), with the plan's stations, named from the streets nearest
the map's dots.

Choices made without asking: the line takes the 174th Street yard tracks rather than leaving
the express tracks; the trains cross on the bridge's axis (a new deck or the lower level;
not said); the stations' names and exact places (the map does not label new stations;
Teaneck's two stops are put at Teaneck Road and Queen Anne Road, which with Palisade Avenue
are only 160 m apart; the map's stop near Paramus Road is left out, as the straight there
is too short for a platform); the whole New Jersey part is drawn elevated, though some of it
could be at grade in Route 4's median; side platforms of 183 m; Paterson is a terminal on the
east side of the Main Line south of Broadway. -/
namespace GwbRoute4
open Crayon

def line : Alignment := {
  heading := some 13   -- north under Fort Washington Avenue
  tracks := 2
  ties := {
    start := [
      (1, { way := 711912578, node := some ⟨-73.9388618, 40.8445901⟩ }),   -- the reference: 174th Street yard track 2 (the C's local track on from 168th Street)
      (2, { way := 711912577, reportOnly := true })]                        -- yard track 1 beside it, on the left
  }
  elements := [
    .tangent 272.953,           -- north under Fort Washington Avenue
    .curve 200 40 262.142,      -- left, out onto the bridge
    .tangent 2807.514,          -- the George Washington Bridge; Fort Lee
    .curve (-200) 40 219.984,   -- right, north onto Route 4
    .tangent 1960.665,
    .curve 250 40 198.774,      -- left, Route 4 into Englewood
    .tangent 1186.771,          -- Grand Avenue
    .curve (-800) 60 18.217,
    .tangent 504.344,
    .curve 800 60 157.020,
    .tangent 1742.639,          -- Teaneck Road, Queen Anne Road
    .curve (-800) 60 14.804,
    .tangent 558.585,
    .curve (-800) 60 157.371,
    .tangent 514.514,           -- River Road
    .curve (-800) 60 77.799,
    .tangent 471.578,           -- New Bridge Landing
    .curve 800 60 149.477,
    .tangent 415.053,
    .curve 800 60 228.529,
    .tangent 3274.314,          -- Forest Avenue, Spring Valley Road, Garden State Plaza
    .curve (-800) 60 15.178,
    .tangent 515.881,
    .curve 800 60 248.847,
    .tangent 348.919,
    .curve 800 60 238.918,
    .tangent 2096.035,          -- Saddle River Road, Midland Avenue, Saddle Brook
    .curve (-800) 60 38.292,
    .tangent 514.615,
    .curve (-800) 60 119.110,
    .tangent 2477.384,          -- Broadway: Elmwood Park, East 33rd Street, East 18th Street
    .curve 200 40 278.105,      -- left, south beside the Main Line
    .tangent 332.094]           -- Paterson, and the tail tracks
  levels := [(⟨-73.9430, 40.8498⟩, .bridge)]   -- out of the hill onto the bridge approach
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Fort Lee–Lemoine Avenue" ⟨-73.9685, 40.8548⟩,
  station "Englewood–Grand Avenue" ⟨-73.9809, 40.8789⟩,
  station "Teaneck Road" ⟨-74.0037, 40.8906⟩,
  station "Queen Anne Road" ⟨-74.0120, 40.8933⟩,
  station "River Road" ⟨-74.0275, 40.9007⟩,
  station "New Bridge Landing" ⟨-74.0333, 40.9060⟩,
  station "Forest Avenue" ⟨-74.0548, 40.9161⟩,
  station "Spring Valley Road" ⟨-74.0613, 40.9179⟩,
  station "Garden State Plaza" ⟨-74.0750, 40.9213⟩,
  station "Saddle River Road" ⟨-74.1033, 40.9249⟩,
  station "Midland Avenue" ⟨-74.1129, 40.9225⟩,
  station "Saddle Brook" ⟨-74.1215, 40.9202⟩,
  station "Elmwood Park" ⟨-74.1360, 40.91815⟩,
  station "East 33rd Street" ⟨-74.1417, 40.9182⟩,
  station "East 18th Street" ⟨-74.1556, 40.9184⟩,
  station "Paterson" ⟨-74.1665, 40.9150⟩]

def crayon : Crayon := {
  dir := "crayons/gwb-route-4"
  output := "gwb_route_4.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-73.9388618, 40.8445901⟩   -- the start tie node
  view := "12/40.89/-74.05"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end GwbRoute4
