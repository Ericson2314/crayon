import Crayon.Spec
/-! The proposal: reroute the LIRR Main Line from Harold interlocking along the CSX Fremont
Secondary to a new Jackson Heights station at Roosevelt Avenue, with a connection to the
Port Washington Branch. -/
namespace JacksonHeights
open Crayon

/-- LIRR Main Line reroute: from the Main Line east of Woodside, north along the CSX Fremont
Secondary, then west into Harold interlocking.

Ties: at Sunnyside Junction the existing six tracks are not a parallel band but the fan of
the junction's switches, so only the reference track is exact; the others are reported (the
throat is rebuilt to receive a parallel band). Each track has its own tie: the band's final
straight ends where the reference track (4) meets the existing southern Main Line track at
the 48th Street bridge; the other tracks leave the band there on tails onto their own
tracks, the north pair further railroad-west where the existing tracks have straightened. -/
def lirrMain : Alignment := {
  tracks := 4
  ties := {
    «end» := [
      -- the reference: onto the MOW track at the bridge, which continues west as Grand Central
      -- Branch track D (terminal track 8 joins it; the bridge's bit of ML 4 goes)
      (4, { way := 339978534, node := some ⟨-73.9151686, 40.7504217⟩ }),
      (3, { way := 1024878686, node := some ⟨-73.9151521, 40.7505198⟩, tail := true }),
      (2, { way := 1024878683, node := some ⟨-73.9158936, 40.7506006⟩, tail := true }),
      (1, { way := 1024878682, node := some ⟨-73.9159036, 40.7506387⟩, tail := true }),
      -- the Port Washington pair onto the existing Port Washington routes across the bridges:
      -- track "2" north of everything, track "6" between the Main Line tracks. Both leave the
      -- band early; 6 crosses the southern NEC track and runs beside the northernmost one (the
      -- node's own spacing from it) into the throat, 5 beside the southern one, crossing nothing.
      (6, { way := 46746199, node := some ⟨-73.9151079, 40.7508255⟩, tail := true, leave := 640,
            beside := [127843346, 220546623, 46746219, 1024906295, 46746216] }),
      (5, { way := 46746194, node := some ⟨-73.9151446, 40.7505862⟩, tail := true, leave := 640,
            beside := [110299707, 220546624, 46746215, 1024878684, 46746214] })]
    start := [
      (1, { way := 247950577, node := some ⟨-73.8788293, 40.7320964⟩ }),   -- the reference: ends on this node
      (2, { way := 247950574 }),                                            -- the others: on their way, same slope
      (3, { way := 247950569 }),
      (4, { way := 247950584 })]
  }
  elements := [
    .tangent .fit,
    .curve (-1500) 200 .fit,   -- onto the IBX/CSX corridor (fit: four tracks centred over the CSX track, parallel)
    .tangent .fit,             -- over the IBX, through the Port Washington divergence
    .curve 2500 100 .fit,      -- the gentle bend west onto the BQE once the six tracks are together (fit: arc = skew)
    .tangent .fit,             -- through the station (fit: band centred over BQE+IBX, straight past the platform)
    -- From the station tangent: a curve up onto Broadway's line (above the IND subway), a
    -- straight along it, then a curve down the wedge between the NEC's Hell Gate approach
    -- and the existing LIRR tracks into Sunnyside Junction, onto the existing six tracks
    -- where they cross onto the Harold bridges, so Harold interlocking itself stays as it
    -- is. The fit lengthens the station tangent so the first curve lands on the IND line,
    -- solves the Broadway straight so the second curve lands on the junction tie, and the
    -- final tangent to the node.
    .curve .fit 100 .fit,      -- up to Broadway (fit: arc from the bearings; radius 348 m or gentler, as the line allows)
    .tangent .fit,             -- along Broadway, above the IND subway
    .curve 600 100 .fit,       -- down into the junction (fit: arc from the bearings, and the turn's sign)
    .tangent .fit]             -- onto the existing tracks (fit: length to the tie)
}

/-- Port Washington connection: two tracks of its own (5 and 6, east of the main four) that
run beside the main line from Harold, through the station, and south of it curve east onto
the Port Washington branch at Elmhurst Avenue. Six tracks from Harold to the divergence;
Broadway is wide enough for them. -/
def lirrPw : Alignment := {
  tracks := 2
  divergesFrom := some {
    alignment := "lirr-main"
    near := ⟨-73.8935751, 40.7447774⟩
    chainage := .fit
    tracks := 2
    side := .right
    reverse := true }
  ties := {
    «end» := [
      -- onto the existing Port Washington straight where the curve ends, so no new tangent
      -- duplicates it; the tie ways run on west of these nodes and are removed, their kept
      -- parts redrawn
      (5, { way := 319903753, node := some ⟨-73.8836556, 40.7400978⟩ }),   -- the southern Port Washington track
      (6, { way := 49175604 })]                                            -- the northern one: on its way, same slope
  }
  elements := [
    .curve .fit 100 .fit,      -- fit: radius and arc so track 5 ends on the tie node
    .tangent 30]               -- a short tangent onto the existing straight
}

/-- Jackson Heights: on straight track, elevated over the existing right of way (the CSX
Fremont Secondary and the BQE beside it). South of the Port Washington divergence the four
tracks run centred over the CSX track; once the six tracks are together they bend west (by
whatever angle centres the six-track band over the combined corridor at the station, which
also makes the curve onto Broadway gentler), and the tangent stays straight past the
platform ends by `tangentMargin`.

Platforms in Woodside's pattern: a side platform outside the outermost Main Line track, an
island between the innermost Main Line track and the inner Port Washington track (the Port
Washington pair moves over to make room, with tapers before and after), a side platform
outside the outer Port Washington track; the middle two Main Line tracks are express, no
platform. Widths as measured at Woodside. -/
def station : Station := {
  name := "Jackson Heights"
  on := "lirr-main"
  near := ⟨-73.8927, 40.7466⟩   -- where the alignment crosses the 7 train at Roosevelt Avenue
  length := 310                 -- Woodside's: 12 cars
  platforms := [
    { ref := "A", outside := some 4, width := 3.7 },
    { ref := "B", between := some (1, 5), width := 5.0 },
    { ref := "C", outside := some 6, width := 6.0 }]
  edgeGap := 1.6
  taper := 250
  over := some { way := 1418821475, road := "Brooklyn–Queens Expressway", tracks := 6 }
  bendAfterDivergence := 0
  tangentMargin := 20
  -- the IBX's proposed Roosevelt Avenue station (OSM node 13788466359), below the platforms,
  -- and the Flushing Line's 69th Street (the ends of its two platforms, ways 426103098 and
  -- 426103099, which its station area is built around), as the LIRR's Woodside and 61st
  -- Street–Woodside were grouped
  groupedWith := [⟨-73.8942285, 40.7461084⟩,
                  ⟨-73.8974065, 40.7461739⟩, ⟨-73.8953908, 40.7463608⟩,
                  ⟨-73.8974266, 40.7462948⟩, ⟨-73.8954042, 40.7464838⟩]
}

/-- New ML 4 carries straight on from the MOW tie and splits 40 m past it (the new Y, in place
of the old one at switch 6198 which faced the other way), each leg on its own gentle curve:
onto D (landing where D's way begins) and onto terminal track 8 near 30th Avenue. The old
spur, D and 8 east of those landings go. -/
def extras : List Extra := [
  .join "the Y: onto Grand Central Branch track D" 339978534 ⟨-73.9151686, 40.7504217⟩ true (some 40) false
        247955456 ⟨-73.9194381, 40.7497021⟩,
  .join "the Y: onto terminal track 8" 339978534 ⟨-73.9151686, 40.7504217⟩ true (some 40) false
        565313987 ⟨-73.9200507, 40.7494873⟩]

/-- the existing tracks the proposal replaces (removed by the overlay): every LIRR Main Line
and Port Washington Branch way between the Jackson Heights start ties and the Harold end
ties, plus the pieces at Harold that the new junction does away with -/
def replaced (osm : OsmData) (fr : Frame) (as : Alignments) : List Nat := Id.run do
  let main := as.get "lirr-main"; let pw := as.get "lirr-pw"
  let ties (a : RAlignment) (start : Bool) : List Tie := (if start then a.ties.start else a.ties.«end»).map (·.2)
  let tieWays := as.foldl (fun acc (_, a) => acc ++ (ties a true ++ ties a false).map (·.way)) []
  let xOf (ts : List Tie) : Float := fmin (ts.filterMap fun t => t.node.map fun n => (fr.toXY n).x) 0.0
  -- the existing corridor ends where the tails land: the reference tie's node (the ML 1 and
  -- ML 2 tails land further west, on their own lines, which are listed by hand below),
  let west := match (main.ties.«end».find? (·.1 == 4)).bind (·.2.node) with
    | some n => (fr.toXY n).x | none => 0.0
  -- and starts at the start ties (Main Line) / the Port Washington ties (the branch)
  let eastMain := xOf (ties main true)
  let eastPw := xOf (ties pw false)
  let mut replaced : List Nat := []
  for id in osm.order do
    let w := osm.way id
    if w.tag "railway" != some "rail" then continue
    let line := (w.tag "ref").getD ((w.tag "name").getD "")
    let east : Option Float :=
      if w.tag "operator" == some "Long Island Rail Road" then
        if line == "MLN" || line == "LIRR Main Line" then some eastMain
        else if line == "PWS" then some eastPw else none
      else if w.tag "operator" == none && w.tag "service" == some "crossover" then some eastMain   -- untagged crossovers between those tracks
      else none
    match east with
    | none => continue
    | some east =>
      let xs := w.geometry.toList.map fun p => (fr.toXY p).x
      if !xs.isEmpty && fmin xs 0.0 >= west - 1.0 && fmax xs 0.0 <= east + 1.0 && !tieWays.contains id then
        replaced := id :: replaced
  -- the eastern tie ways (the Main Line's start, the Port Washington end) run on west of their
  -- tie nodes into the replaced stretch, so they go too; the export redraws their kept parts
  -- east of the ties
  replaced := replaced ++ (ties main true).map (·.way) ++ (ties pw false).map (·.way)
  -- Harold: the tails of tracks 1 and 2 land at the west ends of their tie ways, so those ways
  -- and the ML 1 / ML 2 pieces between them and the bridge are east of the new tracks; the MOW
  -- spur is redrawn as ML 4; ML 4 from 8's old merge to the MOW goes; D and terminal track 8
  -- east of the new Y go (their ways span the Y, so the parts that stay are redrawn)
  replaced := replaced ++ [1024878682, 1024878683, 1024878686,   -- tie ways whose node is their west end
                           46746230, 339978555,                  -- old ML 1 / ML 2 from there to the bridge
                           339978534, 339978529, 1024878681,     -- MOW spur
                           339978557, 1024878680, 1024878679,    -- ML 4 from 8's old merge to the MOW
                           247955456, 565313987,                 -- D and 8 east of the Y
                           -- Port Washington tracks 1 and 2 near 40.738, -73.889: ways newer than
                           -- osm_rail.json (13 September 2026), which OpenRailwayMap now draws there
                           1564937978, 1564937979]
  return (replaced.eraseDups.toArray.qsort (· < ·)).toList

/-- Woodside's LIRR station, which the reroute leaves without trains: the station (its area and
label), its six platforms and its train stop positions, by their ids in OpenRailwayMap's tiles,
and the stop area group outline around it and the subway's 61st Street–Woodside, as the map
draws that outline only around more than one station. The subway station and the entrances
(some shared with it) stay. -/
def woodside : List (String × List TileId) := [
  ("standard_railway_grouped_stations", [.str "node-276233001-train-train-station"]),
  ("standard_railway_text_stations", [.str "node-276233001-train-train-station"]),
  ("standard_railway_platforms",
    [321219458, 321219459, 321219460, 321219461, 321219462, 321219463].map (.str s!"way-{·}")),
  ("standard_railway_stop_positions", [2548015280, 276231993, 7087293616, 7087293617].map .num),
  ("standard_railway_grouped_station_areas", [.num 11195308])]

def crayon : Crayon := {
  dir := "crayons/jackson-heights"
  output := "lirr_reroute.geojson"
  alignments := [("lirr-main", lirrMain), ("lirr-pw", lirrPw)]
  main := "lirr-main"
  stations := [station]
  extras
  trackSpacing := 3.95   -- as measured between the Main Line tracks (13 ft)
  origin := ⟨-73.8788293, 40.7320964⟩   -- the main line's start tie node
  view := "13/40.745/-73.9"
  replaced
  removesAlso := woodside
}

end JacksonHeights
