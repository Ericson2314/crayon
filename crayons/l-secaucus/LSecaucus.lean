import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the L to New
Jersey, as revised: in place of the Hudson-Bergen Light Rail's northern route rather than to
Secaucus. From the L's tail tracks west of 8th Avenue the line carries on west under 14th
Street, bends south-west at the river and crosses under the Hudson straight to Hoboken
Terminal, where it turns north into its own station beside the 7's (`seven-hoboken`), grouped
with it for the transfer. It then runs north under Park Avenue beside the 7, through the middle
of Hoboken (8th Street, 14th Street, each beside the 7's station), and on under Weehawken along
the light rail's route by the foot of the Palisades to Lincoln Harbor and a terminal at Port
Imperial.

The 7 and the L are one north–south subway through central Hoboken, two lines side by side on
separate tracks (the L 20 m east of the 7, so their side platforms clear each other): the 7
goes on south from Hoboken Terminal, the L north. Park Avenue because it halves the width of
Hoboken, for riders on both sides. North of Hoboken the 7 turns east to its Hudson tunnel across
the L's line; the L passes beneath it (no crossing at grade, no shared track).

The light rail's northern route, Hoboken Terminal to Port Imperial, goes (`replaced`) with its
stations (`removesAlso`): the subway replaces it. From Port Imperial on, the light rail's
tunnel under Weehawken to Bergenline Avenue and Tonnelle Avenue is the Northern
Boulevard–50th Street trunk's (`northern-boulevard-50th`, `olive-trunk-nj`), as in Alon's plan,
with the light rail's tracks in Port Imperial station kept for it. The L does not share it: it
ends at Port Imperial in its own station, south of the trunk's, grouped with it. Alon's L
through Union City to Secaucus Junction is not drawn; the trunk serves Bergenline, Tonnelle
and Secaucus (Harmon Meadow) in its place.

Laid out by `crayon plan` through the stations.

No station at 11th Avenue and 24th Street: the L no longer goes there.

Choices made without asking: the stations' names and places; side platforms of 183 m (an
8-car L is 146 m; room to lengthen); a 150 m curve into Hoboken Terminal; all in tunnel. -/
namespace LSecaucus
open Crayon

def line : Alignment := {
  heading := some 299   -- west under 14th Street
  tracks := 2
  ties := {
    start := [
      (1, { way := 815767574, node := some ⟨-74.001761, 40.739409⟩ }),   -- the reference: tail track 1 west of 8th Avenue
      (2, { way := 554402300, reportOnly := true })]                     -- tail track 2 beside it
  }
  elements := [
    .tangent 491.967,           -- under 14th Street
    .curve 400 40 368.476,      -- left, south-west at the river
    .tangent 1880.706,          -- under the Hudson, to Hoboken Terminal
    .curve (-150) 40 305.653,   -- right, round north under the terminal's yard
    .tangent 2623.557,          -- north under Park Avenue: Hoboken Terminal, 8th Street, 14th Street
    .curve (-300) 40 55.263,    -- right, onto the light rail's route under Weehawken
    .tangent 1981.844]          -- Lincoln Harbor, Port Imperial, and the tail tracks
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6, groupedWith }

def stations : List Station := [
  station "Hoboken Terminal" ⟨-74.0339, 40.7362⟩ [⟨-74.03414, 40.7362⟩, ⟨-74.0288, 40.7355⟩],   -- with the 7's beside it, and PATH's
  station "8th Street" ⟨-74.0307, 40.7465⟩ [⟨-74.03096, 40.7465⟩],                            -- with the 7's
  station "14th Street" ⟨-74.0286, 40.7535⟩ [⟨-74.02882, 40.7535⟩],
  station "Lincoln Harbor" ⟨-74.0236, 40.7625⟩,
  station "Port Imperial" ⟨-74.0155, 40.7722⟩ [⟨-74.0123, 40.7758⟩]]                         -- with the trunk's

/-- the light rail from its Hoboken Terminal stub to Port Imperial: the terminal and its throat,
the route by 2nd Street and 9th Street–Congress Street along the foot of the Palisades, and on
to Lincoln Harbor and the south end of Port Imperial station -/
def lightRail : List Nat :=
  [232065106, 445036976, 445036977, 445036978, 27151978, 232065099, 232065102, 800487243,
   800487244, 800487245, 415669157, 232065107, 800487252, 800487253, 415668903, 26974150,   -- the terminal
   267704824, 267704825, 267704826, 267704827, 267704828, 800487204, 800487205, 800487206,
   800487207, 25362621, 26737211, 26737220, 1225579891, 232065155,                          -- the junction
   415668904, 415668905, 415668906, 415668907, 95348494, 95348495, 95348496, 95348480,
   800487248, 800487249, 800487250, 800487251, 95348478, 95348493, 95348484, 95348485,
   95348180, 95348182, 95348183, 95348186, 95348187, 95485723, 800487240, 11630215,         -- to 2nd Street
   800487239, 800487241, 800487242, 800487284, 800487285, 800487237, 800487233, 800487235,
   800487236, 800487238, 800487232, 800487234, 232065075, 527324448, 95485710,               -- 9th Street–Congress Street
   27648271, 320661540, 27054825, 232065103]                                                -- Lincoln Harbor

/-- a light rail station's node, in the two station layers of OpenRailwayMap's tiles -/
def lrStation (n : Nat) : List (String × List TileId) :=
  [("standard_railway_grouped_stations", [.str s!"node-{n}-light_rail-light_rail-station"]),
   ("standard_railway_text_stations", [.str s!"node-{n}-light_rail-light_rail-station"])]

/-- the light rail's stations the L replaces (2nd Street, 9th Street–Congress Street, Lincoln
Harbor) and its Hoboken Terminal platforms, with their stop positions -/
def removedStations : List (String × List TileId) :=
  ([6996721553, 7681854809, 7681854810].flatMap lrStation) ++
  [("standard_railway_platforms", [325123524, 325123523, 26808021, 26808022, 544151825, 544151826,
      279410756].map fun n => .str s!"way-{n}"),
   ("standard_railway_stop_positions", [2404083887, 2404084056, 2404083498, 294081606, 6996721554,
      7681854808, 293337366, 4695166589, 295870203].map .num)]

def crayon : Crayon := {
  dir := "crayons/l-secaucus"
  output := "l_secaucus.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.001761, 40.739409⟩   -- the start tie node
  view := "13.4/40.755/-74.022"
  level := .tunnel
  replaced := fun _ _ _ => lightRail
  removesAlso := removedStations
}

end LSecaucus
