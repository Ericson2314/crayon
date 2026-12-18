import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 6 to
PATH, as revised: the 6 runs through from Lexington Avenue into PATH's Downtown Hudson Tubes,
and on PATH's own tracks by Exchange Place and Newport to Hoboken.

PATH's service pattern with it, each pair of tubes carrying one service and no two services
sharing track (Alon deinterlines PATH; the services here are as revised, not their own):

- the 6: Lexington Avenue, Brooklyn Bridge–City Hall, a new World Trade Center station, the
  downtown tubes, Exchange Place, Newport, Hoboken. In Alon's plan the 6 runs to Newark and the
  7 to Hoboken; here the 7 leaves PATH alone and runs on the light rail's route instead.
- the uptown tubes: a shuttle from 33rd Street by Christopher Street that stub-ends at
  Hoboken (Alon's Hoboken–Herald Square shuttle). It no longer runs on through Newport to
  Journal Square as today's Journal Square–33rd Street trains do: Newport has the 7.
- Newark–Harrison–Journal Square–Grove Street: stub-ends at Exchange Place. It no longer runs
  into the downtown tubes, which are the 6's, and its World Trade Center loop is gone.

What the tool draws of that is this crayon: the new tracks from the 6 to the tubes, the World
Trade Center loop removed, and the junction tracks between the services kept for moves and
emergencies but out of revenue service (redrawn as service track, `nonRevenue`): at the west
end of the uptown tubes the links south to Newport (so the uptown shuttle reaches only
Hoboken), and west of Exchange Place tracks J and K between the Newport tracks and the Grove
Street ones (today's Journal Square–33rd Street route). What it cannot draw, being changes on existing track, is said here:

- At Exchange Place the Newark line's tracks (G and H from Grove Street) join the 6's (E and F)
  just west of the platforms, and Exchange Place's only platforms are on E and F. The Newark
  line cannot stub-end there on its own tracks without new platforms on G and H (where the
  sidings between them are, west of the station); until then it would have to share the
  station tracks with the 6. Not drawn: the links there (G and H onto E and F) are left as
  they are.
- At Hoboken the 6 (from Newport) and the uptown shuttle (from the tubes) meet on the
  terminal's approach, about 150 m from the platforms, and share the throat. Separating them
  needs the terminal's tracks divided between them (the shuttle on the north ones, the 6 on
  the south ones) and the throat rebuilt; not drawn.
- New buffer stops at the two stub ends (the Newark line's west of Exchange Place, the shuttle's
  at Hoboken) are on existing track and are not drawn.

The new line: from the south end of Brooklyn Bridge–City Hall, off the 6's local tracks before
they go on into the City Hall loop (the 6's loop stays, for turning trains short), the two
tracks turn west and run straight, west-north-west under Park Place, to a new World Trade Center
station under Barclay Street between Church Street and West Broadway, north of the World Trade
Center site, east–west along the straight (not on PATH's north–south loop platforms). West of
it the tracks part, each on into its own downtown tube (`north`, PATH's track E; `south`,
track F, which comes ashore 115 m further south), joining each on its line under West Street.
No new track crosses or joins another service's.

PATH's World Trade Center loop, where its trains turn today, goes: the through 6 needs no loop.
Removed are the loop's tracks and the station tracks on it (ways 802613130–802613144,
802613147, 802613148, 801519260), track F's last piece into it (1547121850), the station and its
platforms and stop positions (`removesAlso`). The ties are on the tubes a little west of where the
loop began (track E's way 46346126, track F's 539026421), the new tracks coming onto the tubes'
lines further east.

Choices made without asking: the station's site (Barclay/Vesey, by the Oculus and Fulton
Center) and platform length (160 m, a 10-car 6 train; PATH's platforms elsewhere are shorter, and
lengthening them is not drawn); curves of 150 m off the locals; the 6's IRT cars are narrower than
PATH's, so the 6 on PATH needs gap fillers or PATH-width cars (as Alon's plan has it). -/
namespace SixPath
open Crayon

def line : Alignment := {
  heading := some 223   -- south-west off the end of the station
  tracks := 2
  ties := {
    start := [
      (1, { way := 817018809, node := some ⟨-74.0044446, 40.7128632⟩ }),   -- the reference: local track 1, at the station's south end
      (2, { way := 813742873, reportOnly := true })]                      -- local track 4 beside it
  }
  elements := [
    .tangent 25,
    .curve (-150) 40 112,       -- right, west towards the tubes
    .tangent 441]               -- straight west under Park Place and Barclay Street: World Trade Center, to where the tracks part
  bufferAtEnd := some false
}

/-- track 1 (the north one) on into the north tube, PATH's track E: a slight reverse curve
south onto the tube's line -/
def north : Alignment := {
  start := some ⟨-74.01179413, 40.7129869⟩   -- `line`'s track 1 at its end
  bearing := 281.3                            -- `line`'s end bearing
  tracks := 1
  ties := {
    «end» := [(1, { way := 46346126, node := some ⟨-74.0177482, 40.7135354⟩ })]   -- track E in the tube, 320 m west of its end (the new track comes onto its line east of here)
  }
  elements := [
    .curve 200 0 46,            -- left, towards the tube
    .tangent .fit,              -- (fit: length so the curve lands on the tube)
    .curve (-200) 0 .fit,       -- right, onto the tube's line (fit: arc from the bearings)
    .tangent .fit]              -- to the tie (fit)
  bufferAtStart := some false
}

/-- track 2 (the south one) on into the south tube, PATH's track F, which comes ashore 115 m
south of track E: a reverse curve south onto its line -/
def south : Alignment := {
  start := some ⟨-74.01180319, 40.71295254⟩   -- `line`'s track 2 at its end
  bearing := 281.3
  tracks := 1
  ties := {
    «end» := [(1, { way := 539026421, node := some ⟨-74.0166411, 40.7122417⟩ })]   -- track F in the tube, 145 m west of its end (the new track comes onto its line east of here)
  }
  elements := [
    .curve 150 0 100,          -- left, south towards the tube
    .tangent .fit,              -- (fit: length so the curve lands on the tube)
    .curve (-150) 0 .fit,       -- right, onto the tube's line (fit: arc from the bearings)
    .tangent .fit]              -- to the tie (fit)
  bufferAtStart := some false
}

/-- the new World Trade Center station, east–west on the straight, under Barclay Street between
Church Street and West Broadway: two side platforms -/
def station : Station := {
  name := "World Trade Center"
  on := "line"
  near := ⟨-74.0105, 40.7128⟩
  length := 160
  platforms := [
    { ref := "A", outside := some 1, width := 4.5 },
    { ref := "B", outside := some 2, width := 4.5 }]
  edgeGap := 1.6
  -- the World Trade Center complex: Chambers Street–WTC / Park Place, WTC Cortlandt and Cortlandt
  -- Street, Fulton Center (beyond `transferRadius`'s reach from the platforms, so named here)
  groupedWith := [⟨-74.0090, 40.7133⟩, ⟨-74.0119, 40.7113⟩, ⟨-74.0111, 40.7104⟩, ⟨-74.0079, 40.7102⟩]
}

/-- PATH's World Trade Center loop, which the through 6 makes unnecessary: the loop and the
station tracks on it, and track F's last piece into it -/
def loop : List Nat :=
  [801519260, 802613130, 802613131, 802613132, 802613133, 802613134, 802613135, 802613136,
   802613137, 802613138, 802613139, 802613140, 802613141, 802613142, 802613143, 802613144,
   802613147, 802613148, 1547121850]

/-- the junction tracks between services, kept for moves and emergencies but out of revenue
service: at the west end of the uptown tubes, the links south to Newport (the uptown shuttle now
runs only to Hoboken); west of Exchange Place, tracks J and K between the Newport tracks (the 6's)
and the Grove Street ones (the Newark line's), today's Journal Square–33rd Street route -/
def uptownToNewport : List Nat := [1547121844, 1547121845, 1547121846, 1547121847]
def newportToGrove : List Nat := [802633290, 556416275, 802636510, 802633291, 46340188]

/-- the old World Trade Center station and its platforms and stop positions, by their ids in
OpenRailwayMap's tiles -/
def oldStation : List (String × List TileId) := [
  ("standard_railway_grouped_stations", [.str "node-1279337146-subway-subway-station"]),
  ("standard_railway_text_stations", [.str "node-1279337146-subway-subway-station"]),
  ("standard_railway_platforms", [.str "way-802613145", .str "way-802613146", .str "way-802613149", .str "way-804753833"]),
  ("standard_railway_stop_positions", [.num 7507601655, .num 7507629431, .num 7507629433, .num 7507629439, .num 7507629441])]

def crayon : Crayon := {
  dir := "crayons/six-path"
  output := "six_path.geojson"
  alignments := [("line", line), ("north", north), ("south", south)]
  main := "line"
  kind := .subway
  stations := [station]
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  extras := [
    .nonRevenue "PATH: uptown tubes to Newport, non-revenue" uptownToNewport "crossover",
    .nonRevenue "PATH: Newport to Grove Street (tracks J and K), non-revenue" newportToGrove "crossover"]
  trackSpacing := 3.9
  origin := ⟨-74.0044446, 40.7128632⟩   -- the start tie node
  view := "15.5/40.7135/-74.012"
  level := .tunnel
  replaced := fun _ _ _ => loop ++ uptownToNewport ++ newportToGrove
  removesAlso := oldStation
}

end SixPath
