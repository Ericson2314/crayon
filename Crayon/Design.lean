import Crayon.Basic
/-! The proposed alignment, as a railway horizontal alignment: a start point and bearing, then
tangents and curves. A curve is spiral-in, circular arc, spiral-out (Euler spirals, so
curvature ramps linearly); its radius is signed, positive turning left, negative turning
right. Lengths in metres, bearings in degrees clockwise from north.

This is the design: what is chosen. Numbers that follow from it (where the ties put the
start, the curve arcs and tangent lengths that land on them, the divergence chainage) are
`fit`, solved by the fitter into fit.json; `Crayon.Resolve` merges the two. -/
namespace Crayon

/-- a design number that the fit solves, or one that is chosen -/
inductive Fittable
  | fit
  | val (x : Float)
deriving Repr, Inhabited

instance : OfScientific Fittable := ⟨fun m s e => .val (OfScientific.ofScientific m s e)⟩
instance : OfNat Fittable n := ⟨.val n.toFloat⟩
instance : Neg Fittable := ⟨fun | .val x => .val (-x) | .fit => .fit⟩

inductive DesignElement
  | tangent (length : Fittable)
  | curve (radius : Fittable) (spiral : Float) (arc : Fittable)
deriving Repr, Inhabited

/-- where one of our tracks joins an existing OSM track: a way, and for the reference track
the exact node. `tail`: at a through alignment's end, the track leaves the band on a curve
and tangent (the ladder) onto its own way, at least `leave` metres before the end, and with
`beside` first swinging onto a line parallel to those existing ways. -/
structure Tie where
  way : Nat
  node : Option LonLat := none
  tail : Bool := false
  leave : Float := 0.0
  beside : List Nat := []
deriving Repr, Inhabited

structure Ties where
  start : List (Nat × Tie) := []   -- track number → tie
  «end» : List (Nat × Tie) := []
deriving Repr, Inhabited

inductive Side | east | west
deriving Repr, Inhabited, DecidableEq

structure Divergence where
  alignment : String
  near : LonLat          -- where the connection leaves the main alignment
  chainage : Fittable    -- exact divergence chainage, metres
  tracks : Nat           -- its own tracks, numbered after the main line's
  side : Side            -- beside the main line's outermost track on this side
  reverse : Bool         -- runs the other way along the parent
deriving Repr, Inhabited

structure Alignment where
  start : Option LonLat := none   -- none: from the start tie
  bearing : Fittable := .fit
  tracks : Nat
  ties : Ties := {}
  divergesFrom : Option Divergence := none
  elements : List DesignElement
deriving Repr, Inhabited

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
    side := .east
    reverse := true }
  ties := {
    «end» := [
      -- onto the existing Port Washington straight where the curve ends, so no new tangent
      -- duplicates it; the tie ways run on west of these nodes and are hidden, their kept
      -- parts redrawn
      (5, { way := 319903753, node := some ⟨-73.8836556, 40.7400978⟩ }),   -- the southern Port Washington track
      (6, { way := 49175604 })]                                            -- the northern one: on its way, same slope
  }
  elements := [
    .curve .fit 100 .fit,      -- fit: radius and arc so track 5 ends on the tie node
    .tangent 30]               -- a short tangent onto the existing straight
}

def alignments : List (String × Alignment) := [("lirr-main", lirrMain), ("lirr-pw", lirrPw)]

/-- a platform: a side platform `outside` a track, or an island `between` two -/
structure Platform where
  ref : String
  outside : Option Nat := none
  between : Option (Nat × Nat) := none
  width : Float
deriving Repr, Inhabited

/-- the existing right of way the station sits over: the CSX track (future IBX) and the BQE
beside it (to be demolished), and how many tracks the band has there -/
structure Over where
  way : Nat
  road : String
  tracks : Nat
deriving Repr, Inhabited

structure Station where
  name : String
  on : String
  near : LonLat            -- centre
  length : Float           -- platform length, metres
  platforms : List Platform
  edgeGap : Float          -- platform edge to track centreline, metres
  taper : Float            -- metres over which tracks move to their station spacing
  over : Over
  bendAfterDivergence : Float   -- metres north of the divergence before the bend starts
  tangentMargin : Float    -- straight track past the platform ends
deriving Repr, Inhabited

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
  over := { way := 1418821475, road := "Brooklyn-Queens Expressway", tracks := 6 }
  bendAfterDivergence := 0
  tangentMargin := 20
}

/-- loose pieces of new track that are not part of an alignment: fix-ups in the existing
throat, drawn as proposed track -/
inductive Extra
  /-- from `fromNode` on `fromWay` (walked backwards with `reverse`), `after` metres of straight,
  then a curve and tangent onto `toNode` of `toWay` -/
  | join (name : String) (fromWay : Nat) (fromNode : LonLat) (reverse : Bool) (after : Option Float)
         (atNode : Bool) (toWay : Nat) (toNode : LonLat)
  /-- existing ways chained end to end, optionally only `between` two nodes -/
  | along (name : String) (ways : List Nat) (between : Option (LonLat × LonLat))
deriving Repr, Inhabited

/-- New ML 4 carries straight on from the MOW tie and splits 40 m past it (the new Y, in place
of the old one at switch 6198 which faced the other way), each leg on its own gentle curve:
onto D (landing where D's way begins) and onto terminal track 8 near 30th Avenue. The old
spur, D and 8 east of those landings go. -/
def extras : List Extra := [
  .join "the Y: onto Grand Central Branch track D" 339978534 ⟨-73.9151686, 40.7504217⟩ true (some 40) false
        247955456 ⟨-73.9194381, 40.7497021⟩,
  .join "the Y: onto terminal track 8" 339978534 ⟨-73.9151686, 40.7504217⟩ true (some 40) false
        565313987 ⟨-73.9200507, 40.7494873⟩]

/-- metres between track centres, as measured between the Main Line tracks (13 ft) -/
def trackSpacing : Float := 3.95

end Crayon
