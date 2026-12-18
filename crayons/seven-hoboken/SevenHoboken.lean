import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 7 to
Hoboken and on, as revised, down the Hudson-Bergen Light Rail's route through Jersey City in
place of the light rail. From the end of the 7's tail tracks under 11th Avenue the line
carries on south under 11th Avenue, turns west under the Hudson, comes round under Weehawken
just north of Hoboken and runs south under Park Avenue, through the middle of Hoboken, to its
own station at Hoboken Terminal, then on south under the light rail's route: Newport,
Harborside, Exchange Place, then west under Essex Street to Marin Boulevard and Jersey Avenue,
coming up beside the light rail's curve north of Liberty State Park onto its tracks, which are
grade-separated from there on (the old Central Railroad of New Jersey line): Liberty State Park
and on down the Bayonne branch, where `ballpark-bayonne` carries it to Staten Island. The 7
ties onto PATH nowhere: PATH from Hoboken through Newport and Exchange Place is the 6's
(`six-path`).

Park Avenue because it halves the width of Hoboken: riders east towards the waterfront and west
towards the Palisades are both within reach (Alon's map has Bloomfield Street, the waterfront
version was drawn only to turn into PATH's east-facing Hoboken station). Stations cover the
length of the town: 14th Street, 8th Street, Hoboken Terminal.

The whole line is in tunnel to the light rail's curve north of Liberty State Park: under
Weehawken, Hoboken and the old Erie yards, then under (or beside) the light rail's at-grade and
street-running track it replaces, beneath PATH's Hoboken approach and its Exchange Place–Grove
Street tracks (crossings at different depths, no shared track). The light rail's track from
Hoboken Terminal to the curve north of Liberty State Park goes (`replaced`) with its stations
(`removesAlso`): the subway replaces the light rail there. Its own Hoboken Terminal stub and its
route north go with the L (`l-secaucus`). The light rail's West Side Avenue branch is kept, as
the start of the Newark line (`hblr-newark`); it meets the 7 at Liberty State Park on the
existing junction, which the tool cannot separate: the 7 and the Newark line share the light
rail's tracks between the junction and the tie (see `hblr-newark`).

The Hoboken Terminal station is under the west end of the terminal's yard, about 550 m west of
the PATH and NJ Transit concourse, and side by side with the L's (`l-secaucus`), grouped with
it and with the terminal for the transfer.

No station at 11th Avenue and 24th Street, where the plan has one shared with the L: the L no
longer goes there (it comes under the Hudson from 14th Street straight to Hoboken Terminal), and
the two lines share no track.

Choices made without asking: the stations' names and places; side platforms of 171 m, an
11-car 7 train; curves of 150 m in Weehawken and at Essex Street; the map's extra 7 stop at
10th Avenue and 41st Street is on the existing line and is not drawn. -/
namespace SevenHoboken
open Crayon

def line : Alignment := {
  heading := some 209   -- south-west down 11th Avenue
  tracks := 2
  ties := {
    start := [
      (1, { way := 815757674, node := some ⟨-74.0029385, 40.7546139⟩ }),   -- the reference: tail track 1, under 11th Avenue
      (2, { way := 176078835, reportOnly := true })]                        -- tail track 2 beside it
    «end» := [
      (1, { way := 888316577, node := some ⟨-74.0548192, 40.711921⟩ }),   -- onto the light rail's southbound track north of Liberty State Park
      (2, { way := 888316578, reportOnly := true })]                      -- and its northbound one
  }
  elements := [
    .tangent 346.914,
    .curve 3000 16 0.117,       -- the tail tracks' slight bend
    .tangent 274.337,           -- down 11th Avenue, no stop
    .curve (-200) 40 321.083,   -- right, north-west under the Hudson
    .tangent 1562.463,          -- under the Hudson
    .curve 150 40 271.482,      -- left, round under Weehawken onto Park Avenue
    .tangent 3343.399,          -- south under Park Avenue: 14th Street, 8th Street, Hoboken Terminal; Newport
    .curve 600 60 181.246,      -- left, onto the line of Hudson Street
    .tangent 1215.985,          -- Harborside, Exchange Place
    .curve (-150) 40 249.218,   -- right, west under Essex Street
    .tangent .fit,              -- Essex Street, Marin Boulevard, Jersey Avenue (fit: length so the curve lands on the light rail)
    .curve 150 40 .fit,         -- left, south onto the light rail (fit: arc from the bearings)
    .tangent .fit]              -- onto its tracks (fit: length to the tie)
  levels := [(⟨-74.05545, 40.71430⟩, .surface)]   -- up beside the light rail's curve, north of Liberty State Park
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 171, platforms := sides, edgeGap := 1.6, groupedWith }

/-- the Hoboken Terminal transfer: the L's station beside this one, and PATH's and NJ Transit's -/
def hobokenTerminal : List LonLat := [⟨-74.0339, 40.7362⟩, ⟨-74.0288, 40.7355⟩, ⟨-74.0275, 40.7353⟩]

def stations : List Station := [
  station "14th Street" ⟨-74.02882, 40.7535⟩ [⟨-74.0286, 40.7535⟩],   -- with the L's, beside it
  station "8th Street" ⟨-74.03096, 40.7465⟩ [⟨-74.0307, 40.7465⟩],
  station "Hoboken Terminal" ⟨-74.03414, 40.7362⟩ hobokenTerminal,
  station "Newport" ⟨-74.0361, 40.7297⟩,
  station "Harborside" ⟨-74.0349, 40.7195⟩,
  station "Exchange Place" ⟨-74.0343, 40.7160⟩,
  station "Essex Street" ⟨-74.0385, 40.7133⟩,
  station "Marin Boulevard" ⟨-74.0433, 40.7143⟩,
  station "Jersey Avenue" ⟨-74.0478, 40.7149⟩]

/-- the light rail from the junction south of its Hoboken Terminal stub to the curve north of
Liberty State Park, where the 7 takes over its tracks: the Newport viaduct, the at-grade and
street-running track by Harsimus Cove, Harborside, Exchange Place and along Essex Street, Marin
Boulevard and Jersey Avenue, and the short tunnel before the curve -/
def lightRail : List Nat :=
  [232065112, 267704821, 26972367, 267704822, 267704823, 267704829,             -- Newport viaduct
   267704820, 416293624, 416293625, 416293626, 416293627, 1036214094, 96021658,  -- Newport, Harsimus Cove
   800487255, 800487256, 800487257, 800487254, 96021659, 96021660,              -- Harborside
   96021655, 11629982, 96021663, 800487259, 800487260, 96021656,                -- Exchange Place, Essex Street
   800487258, 800487261, 888316579, 888316580,                                  -- Marin Boulevard, Jersey Avenue
   888316577, 888316578]                                                        -- the tie ways (their part south of the tie is redrawn)

/-- a light rail station's node, in the two station layers of OpenRailwayMap's tiles -/
def lrStation (n : Nat) : List (String × List TileId) :=
  [("standard_railway_grouped_stations", [.str s!"node-{n}-light_rail-light_rail-station"]),
   ("standard_railway_text_stations", [.str s!"node-{n}-light_rail-light_rail-station"])]

/-- the light rail's stations the 7 replaces (Newport, Harsimus Cove, Harborside, Exchange
Place, Essex Street, Marin Boulevard, Jersey Avenue), with their platforms and stop positions -/
def removedStations : List (String × List TileId) :=
  ([2731261234, 2063107809, 295870178, 295870180, 295870181, 295870188, 6996754371].flatMap lrStation) ++
  [("standard_railway_platforms", [397489918, 397489916, 397489915, 542922768, 1080978016, 1080608568,
      333171731, 333171730, 1079810987, 1079810988, 542747823].map fun n => .str s!"way-{n}"),
   ("standard_railway_stop_positions", [7681854802, 7681854803, 7681854800, 7681854801, 7681854799,
      7681854798, 7681854797, 7681854796, 7681854794, 7681854795, 7681854793, 7681854792, 295870189,
      3924449743].map .num)]

def crayon : Crayon := {
  dir := "crayons/seven-hoboken"
  output := "seven_hoboken.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.0029385, 40.7546139⟩   -- the start tie node
  view := "13.4/40.736/-74.030"
  level := .tunnel
  replaced := fun _ _ _ => lightRail
  removesAlso := removedStations
}

end SevenHoboken
