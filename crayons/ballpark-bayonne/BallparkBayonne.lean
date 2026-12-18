import Crayon.Spec
/-! The idea: the Staten Island Railway's Richmond County Bank Ballpark station, on the short
stub of the old North Shore Branch just west of St. George (closed since 2010; an island
platform with track on one side only, the other trackway empty), double-tracked, and the line
carried on west along the North Shore Branch's right of way and over a new bridge across the
Kill Van Kull to Bayonne, where it joins the Hudson-Bergen Light Rail's Bayonne branch south
of 22nd Street. In Alon Levy's plan (the `assume-normal-costs` group) the 7 takes that branch
over by a Jersey City subway from Exchange Place; with this bridge, the Staten Island Railway
and `tottenville-perth-amboy` (over the Arthur Kill), it could then run from Perth Amboy to
Flushing. The catch is the loading gauge: the 7 is IRT, narrow cars, and the Staten Island
Railway runs B Division cars, so through service needs gap fillers at one line's platforms or
a decision on one gauge for both.

The layout. The existing single track out of the St. George throat (way 796577952, off the
switch that splits it to the wye and yard track 12) stays as far as the ballpark station's
south end; there the new line takes over, the existing track as its track 1 and a new track 2
on the empty side of the island, which leaves track 1 by a turnout south of the platform (the
throat is too cramped to double: within 90 m the single track splits three ways, so the two
tracks pinch to one there, as many terminal approaches do). Past the station the line follows
the North Shore Branch's right of way west, a planner's tangents and curves along it (the
right of way is mapped only in pieces; between New Brighton and Snug Harbor it is drawn along
the guide), through Snug Harbor and West Brighton stations, then turns north off it on a 250 m
curve at Port Richmond's east end, straight across the Kill Van Kull and Bergen Point, and
right onto the light rail's line north-east: a station at Port Johnson over the freight
tracks, then along the light rail's single track to its double track below 22nd Street, onto
which both tracks tie.

The light rail's 8th Street goes. Its stub (single track from the double track round the
curve to two platform tracks) is where the line runs, and it cannot be kept as a branch: the
stub ends against the Bayonne Industrial freight tracks, which carry on west in its line, so
the line cannot come into 8th Street's platform from the west and run through, and coming in
from the east would make it a terminal again. Port Johnson, 450 m east of it, is the through
station in its place.

The crossing. The shortest crossing is at the Kill Van Kull's east end, from New Brighton to
Constable Hook, but that lands in Constable Hook's industry 3 km from the light rail; the
right of way west along the North Shore is there for the taking (its reactivation has been
asked for for decades), so the line crosses at the west end instead, about 600 m from shore
to shore. The shipping channel to Port Newark and Elizabeth needs the Bayonne Bridge's 66 m
air draft; a high bridge with 3% grades would need over 2 km of approach each side, which
there is not room for, so this is a vertical-lift bridge, as the Staten Island Railway's own
Arthur Kill bridge is, on approach viaducts at a modest height. The overlay only draws it as
bridge: from the north shore of Staten Island to past Port Johnson, elevated over Bergen
Point and the freight tracks.

Choices made without asking: drawn as a subway (`.subway`), because the Staten Island Railway
runs R211 / R44 subway cars and OpenStreetMap maps it `railway=subway`; side platforms at
Snug Harbor, West Brighton and Port Johnson, 120 m; the ballpark station's island kept, 120 m;
track 2 joins track 1 south of the ballpark station by a turnout rather than doubling the
throat; the wye's legs and St. George's tracks are left as they are; the light rail's double
track is taken as it is mapped (3 m between tracks, so track 2 lands 1.9 m off it). -/
namespace BallparkBayonne
open Crayon

def line : Alignment := {
  heading := some 330   -- north-north-west out of the throat towards the ballpark station
  tracks := 2
  elements := [
    .tangent 126.614,           -- the ballpark station
    .curve 180 40 76.893,       -- left, west along the North Shore
    .tangent 257.987,
    .curve 800 60 519.433,      -- left, past New Brighton
    .tangent 796.183,
    .curve (-600) 60 163.816,   -- right, onto the right of way's straight through Snug Harbor
    .tangent 511.107,           -- Snug Harbor
    .curve 600 60 255.316,      -- left, along Richmond Terrace
    .tangent 821.530,           -- West Brighton
    .curve (-250) 40 470.913,   -- right, off the right of way and out over the Kill Van Kull
    .tangent .fit,              -- north over the Kill Van Kull and Bergen Point (fit: length so the curve lands on the light rail's line)
    .curve (-300) 40 .fit,      -- right, onto the light rail's line (fit: arc from the bearings)
    .tangent .fit]              -- Port Johnson, over the freight tracks, and along the light rail to the tie (fit)
  ties := {
    start := [(1, { way := 450261823, node := some ⟨-74.0766518, 40.644618⟩ })]   -- the reference: the North Shore Branch track at the ballpark station's south end (track 2 joins by `pinch`)
    «end» := [
      (1, { way := 95466092, node := some ⟨-74.1174707, 40.6601252⟩ }),   -- onto the light rail's east track, where its double track begins south of 22nd Street
      (2, { way := 389137960, reportOnly := true })]                      -- its west track beside it (3 m away as mapped)
  }
  levels := [
    (⟨-74.1230, 40.6402⟩, .bridge),    -- the approach viaduct, the lift bridge, and the viaduct over Bergen Point
    (⟨-74.1201, 40.6570⟩, .surface)]   -- down to the light rail's level
}

/-- track 2 into track 1 south of the ballpark station: a turnout, drawn from track 2's start
towards St. George -/
def pinch : Alignment := {
  switchAtEnd := true
  start := some ⟨-74.0767322, 40.6445832⟩   -- `line`'s track 2 at its start
  bearing := 150.352            -- `line`'s start bearing, turned round
  tracks := 1
  ties := {
    «end» := [(1, { way := 796577952, node := some ⟨-74.0761255, 40.643946⟩ })]   -- onto the single track, at the throat's switch
  }
  elements := [
    .curve 100 0 24.435,        -- left, towards track 1 (14°)
    .tangent .fit,              -- (fit: length so the turnout lands on it)
    .curve (-150) 0 .fit,       -- the turnout onto track 1: a tight lead curve, as in the throat
    .tangent .fit]              -- along the single track to the tie (fit)
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def island : List Platform := [{ ref := "A", between := some (1, 2), width := 4.6 }]

def ballpark : Station := {
  name := "Richmond County Bank Ballpark"
  on := "line"
  near := ⟨-74.077004, 40.645088⟩   -- the existing island, between Wall Street and Hamilton Avenue
  length := 120
  platforms := island
  edgeGap := 1.6
  taper := 60   -- track 2 comes in at the island's spacing and narrows to the line's past it
  tangentMargin := 5
}

def snugHarbor : Station := {
  name := "Snug Harbor"
  on := "line"
  near := ⟨-74.1045, 40.6452⟩   -- on Richmond Terrace by Sailors' Snug Harbor
  length := 120
  platforms := sides
  edgeGap := 1.6
}

def westBrighton : Station := {
  name := "West Brighton"
  on := "line"
  near := ⟨-74.1165, 40.6427⟩   -- by Broadway, where the old station was
  length := 120
  platforms := sides
  edgeGap := 1.6
}

def portJohnson : Station := {
  name := "Bayonne–Port Johnson"
  on := "line"
  near := ⟨-74.12317, 40.65352⟩   -- by Linnet Street, south of the freight tracks; the light rail's 8th Street 450 m west
  length := 120
  platforms := sides
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  [450261823, 450261824,                  -- the single track through the ballpark station
   1463386203, 454633046, 142867039,      -- the North Shore Branch's abandoned right of way
   1553757405,
   -- the light rail's single track from its double track south of 22nd Street round to 8th
   -- Street, which the line takes over as far as the curve
   747361471, 389124597, 26746211, 195920967, 721739660, 822735876, 822735877]

/-- the light rail's 8th Street, which loses its tracks to the line: the station (by the tile id
pattern of Woodside's in `jackson-heights`, for a light rail station), its platform, its stop
positions and the buffer stops at the ends of its tracks, by their ids in OpenRailwayMap's tiles -/
def eighthStreet : List (String × List TileId) := [
  ("standard_railway_grouped_stations", [.str "node-2063107836-light_rail-light_rail-station"]),
  ("standard_railway_text_stations", [.str "node-2063107836-light_rail-light_rail-station"]),
  ("standard_railway_platforms", [.str "way-1079614722", .str "way-219357209"]),
  ("standard_railway_stop_positions", [.num 2063107815, .num 7681854804]),
  ("points_of_interest", [.str "node-2063107819", .str "node-2063107820"]),
  ("railway_signals", [.num 2063107819, .num 2063107820])]

def crayon : Crayon := {
  dir := "crayons/ballpark-bayonne"
  output := "ballpark_bayonne.geojson"
  alignments := [("line", line), ("pinch", pinch)]
  main := "line"
  kind := .subway
  stations := [ballpark, snugHarbor, westBrighton, portJohnson]
  trackSpacing := 3.9
  origin := ⟨-74.0766518, 40.644618⟩   -- the start tie node
  view := "14/40.650/-74.103"
  level := .surface
  replaced
  removesAlso := eighthStreet
}

end BallparkBayonne
