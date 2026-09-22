import Crayon.Spec
/-! Fit the free numbers of the design so that its ties hold: at each tie, our reference track
runs along the named OSM way and ends exactly on its node.

- a start tie sets the alignment's start point and bearing directly;
- an end tie on a diverging alignment solves the divergence chainage, the curve's arc and
  radius so a fixed short tangent is collinear with the way and ends on the node;
- the station fit centres the band over the corridor and lands the curve after the station
  on the IND line under Broadway;
- an end tie on a through alignment solves the Broadway straight and the junction curve's
  arc so the reference track is collinear with the way, then the final tangent to the node.
The solved numbers go to fit.json. -/
namespace Crayon.Fit
open Crayon

/-- a straight piece of an existing way -/
structure Seg where
  a : XY
  b : XY

def f3000 : Float := 3000.0
def f20000 : Float := 20000.0
def f1500 : Float := 1500.0
def f2000 : Float := 2000.0
def f250 : Float := 250.0
def f100 : Float := 100.0
def f20 : Float := 20.0
def branchTangent : Float := 30.0   -- the fixed short tangent onto the existing straight
def tol : Float := 1e-4
def tinyDet : Float := 1e-14

-- --- elements as an array, for the fits' overrides ---

def setTangent (els : Array Element) (i : Nat) (t : Float) : Array Element :=
  els.modify i fun e => match e with | .tangent _ => .tangent t | e => e
def setArc (els : Array Element) (i : Nat) (arc : Float) : Array Element :=
  els.modify i fun e => match e with | .curve r ls _ => .curve r ls arc | e => e
def setRadius (els : Array Element) (i : Nat) (r : Float) : Array Element :=
  els.modify i fun e => match e with | .curve _ ls arc => .curve r ls arc | e => e
def tangentOf (els : Array Element) (i : Nat) : Float := match els[i]! with | .tangent t => t | _ => f0
def curveOf (els : Array Element) (i : Nat) : Curve := (els[i]!.curve?).getD ⟨f0, f0, f0⟩

def traceA (fr : Frame) (a : RAlignment) (els : Array Element) : Array Pt := trace (fr.toXY a.start) a.bearing els.toList

-- --- ways ---

/-- bearing of the way segment our tangent overlaps at `node`: for a start tie the segment we
leave along, for an end tie the segment we arrive along (the way may kink at the node);
oriented within 90° of travelBearing -/
def wayDirectionAt (ctx : Ctx) (way : Nat) (node : LonLat) (travelBearing : Float) (atStart : Bool) : Float :=
  let osm := ctx.osm; let segmentBearing := ctx.fr.segmentBearing
  let pts := osm.wayNodes way; let i := osm.nodeIndex way node
  let brg := if i + 1 < pts.size then segmentBearing pts[i]! pts[i + 1]! else segmentBearing pts[i - 1]! pts[i]!
  let forward := Float.abs (turnBetween brg travelBearing) <= deg90   -- does the way run our way?
  -- our tangent overlaps the segment behind the node (end tie) or ahead of it (start tie),
  -- "behind/ahead" in our travel direction
  let useNext := atStart == forward
  let (a, b) :=
    if useNext && i + 1 < pts.size then (pts[i]!, pts[i + 1]!)
    else if !useNext && i > 0 then (pts[i - 1]!, pts[i]!)
    else if i + 1 < pts.size then (pts[i]!, pts[i + 1]!) else (pts[i - 1]!, pts[i]!)
  let brg := segmentBearing a b
  if Float.abs (turnBetween brg travelBearing) <= deg90 then brg else fmod (brg + deg180) deg360

/-- the tie's track that carries a node -/
def reference (ties : List (Nat × Tie)) : Nat × Tie :=
  match ties.find? (·.2.node.isSome) with
  | some t => t
  | none => panic! "a tie needs one track with a node"

def trackOffset (ctx : Ctx) (as : Alignments) (name : String) (track : Nat) : Float :=
  let trackSpacing := ctx.c.trackSpacing
  let a := as.get name
  match a.divergesFrom with
  | none => (offsets trackSpacing a.tracks)[track - 1]!
  | some div =>
    let parent := as.get div.alignment
    let outer := (parent.tracks - 1).toFloat / f2 * trackSpacing
    let side := if div.side == .right then -f1 else f1
    let d := side * (outer + (track.toFloat - parent.tracks.toFloat) * trackSpacing)
    if div.reverse then -d else d

def waySegments (fr : Frame) (osm : OsmData) (way : Nat) : Array Seg :=
  let pts := (osm.wayNodes way).map fr.toXY
  (Array.range (pts.size - 1)).map fun i => ⟨pts[i]!, pts[i + 1]!⟩

/-- the nearest point on some segments, and that segment's bearing -/
structure Nearest where
  point : XY
  bearing : Float
  dist : Float
deriving Inhabited

def nearestOn (segs : Array Seg) (x y : Float) : Nearest := Id.run do
  let mut best : Nearest := ⟨⟨f0, f0⟩, f0, 1e18⟩
  for ⟨a, b⟩ in segs do
    let dx := b.x - a.x; let dy := b.y - a.y; let L := hypot dx dy
    let t := max f0 (min f1 (((x - a.x) * dx + (y - a.y) * dy) / (L * L)))
    let q : XY := ⟨a.x + t * dx, a.y + t * dy⟩
    let d := dist ⟨x, y⟩ q
    if d < best.dist then best := ⟨q, fmod (degrees (Float.atan2 dx dy)) deg360, d⟩
  return best

/-- what the station fit measures at a point: the combined corridor's centre, the CSX track's
nearest point, the CSX bearing turned our way -/
structure Corridor where
  centre : XY
  csx : XY
  bearing : Float

/-- the alignment traced through the station, and where its centre falls -/
structure StationState where
  pts : Array Pt
  s : Float
  pose : Pose

/-- the curve after the station landed on the IND line: how far off the line it ends, the
curve, and the line's bearing there -/
structure Landing where
  lateral : Float
  curve : Element
  wayBearing : Float

/-- the main line traced into the junction for a Broadway straight -/
structure Junction where
  pts : Array Pt
  els : Array Element
  turn : Float
  brgIn : Float
  wb : Float

-- --- start ties: put the reference track on the node, alignment bearing along the way ---

def fitStartTies (ctx : Ctx) (as : Alignments) : IO Alignments := do
  let osm := ctx.osm; let toXY := ctx.fr.toXY; let toLonLat := ctx.fr.toLonLat; let segmentBearing := ctx.fr.segmentBearing
  let mut as := as
  for (name, a) in as do
    if a.ties.start.isEmpty then continue
    let (track, tie) := reference a.ties.start
    let node := tie.node.get!
    let pts := osm.wayNodes tie.way; let i := osm.nodeIndex tie.way node
    let rough := a.heading.getD (segmentBearing pts[if i == 0 then 0 else i - 1]! pts[min (i + 1) (pts.size - 1)]!)
    let brg := wayDirectionAt ctx tie.way node rough true
    let d := trackOffset ctx as name track      -- track = centreline offset by d to the left
    let theta := radians (deg90 - brg)
    let n := toXY node
    let c : XY := ⟨n.x + d * Float.sin theta, n.y - d * Float.cos theta⟩   -- centreline = track shifted right by d
    as := as.set name { a with start := toLonLat c, bearing := brg }
    IO.println s!"{name} start: track {track} on way {tie.way} node, bearing {fixed brg 4}°"
  return as

-- --- end ties on diverging alignments: solve (divergence chainage, arc, radius) ---

def fitEndTies (ctx : Ctx) (as : Alignments) : IO Alignments := do
  let toXY := ctx.fr.toXY; let traceA := traceA ctx.fr
  let mut as := as
  for (name, a) in as do
    match a.divergesFrom with
    | none => continue
    | some div =>
      if a.ties.«end».isEmpty then continue
      let (track, tie) := reference a.ties.«end»
      let node := tie.node.get!
      let parent := as.get div.alignment
      let ppts := traceA parent parent.elements.toArray
      let d := trackOffset ctx as name track
      let n := toXY node
      let els0 := a.elements.toArray
      -- the curve that is solved: the branch's first (any tangent before it is design)
      let ci := (els0.findIdx? fun e => match e with | .curve .. => true | _ => false).getD 0
      let c0 := curveOf els0 ci; let r0 := c0.radius; let arc0 := c0.arc
      -- unknowns: the divergence chainage and, when the design has a straight before the curve,
      -- that straight's length (the radius is then the design's); otherwise the radius. The
      -- curve's arc follows from the bearings (the parent's at the divergence, the way's at the
      -- node), so that the curve ends collinear with the way; then the reference track must end
      -- on the way's line (lateral) with a fixed short tangent before the node (along), so no
      -- new straight duplicates the existing track.
      let ls := c0.spiral
      let solveStraight : Bool := decide (ci > 0)
      let bearingAt (s : Float) : Float :=
        let b := (pointAt ppts s).bearing
        if div.reverse then fmod (b + deg180) deg360 else b
      let wayBearing (s : Float) : Float :=
        wayDirectionAt ctx tie.way node (fmod (bearingAt s + (if r0 > f0 then -deg90 else deg90)) deg360) false
      let arcFor (s R : Float) : Float := max f0 (radians (Float.abs (turnBetween (bearingAt s) (wayBearing s))) * R - ls)
      let radiusOf (v : Float) : Float := if solveStraight then Float.abs r0 else v
      let elsFor (s v : Float) : Array Element :=
        let R := radiusOf v
        let els := setRadius (setArc els0 ci (arcFor s R)) ci (if r0 < f0 then -R else R)
        if solveStraight then setTangent els (ci - 1) v else els
      let traceFor (s v : Float) : Array Pt :=
        trace (pointAt ppts s).xy (bearingAt s) ((elsFor s v).toList.take (ci + 1))       -- up to the end of the curve
      -- (lateral, along, bearing) residuals for the unknowns (chainage, straight or radius)
      let error (v : Vec2) : Vec3 :=
        let p := (traceFor v[0] v[1]).back!
        let wb := wayBearing v[0]
        let theta := radians (deg90 - p.bearing)
        let tx := p.x - d * Float.sin theta; let ty := p.y + d * Float.cos theta     -- reference track end
        let ux := Float.cos theta; let uy := Float.sin theta                        -- travel direction
        let lat := (n.y - ty) * ux - (n.x - tx) * uy                                 -- node's offset left of the track line
        let alongD := (n.x - tx) * ux + (n.y - ty) * uy                              -- node's distance ahead
        #v[lat, alongD - branchTangent, turnBetween p.bearing wb]
      let s0 := if div.chainage >= f0 then div.chainage else (chainageOf ppts (toXY div.near)).s
      let mut sr : Vec2 := #v[s0, if solveStraight then tangentOf els0 (ci - 1) else Float.abs r0]
      let residual (e : Vec3) : Vec2 := #v[e[0], e[1]]
      let norm (e : Vec3) : Float := (residual e).dot (residual e)
      for _ in [0:60] do
        let e0 := error sr
        if max (Float.abs e0[0]) (Float.abs e0[1]) < tol then break
        let h := f1
        let ea := error #v[sr[0] + h, sr[1]]; let eb := error #v[sr[0], sr[1] + h]
        let J : Mat2 := #v[#v[(ea[0] - e0[0]) / h, (eb[0] - e0[0]) / h], #v[(ea[1] - e0[1]) / h, (eb[1] - e0[1]) / h]]
        if Float.abs J.det < tinyDet then break
        let step := J.solveNeg (residual e0)
        -- take the step, halving it while it does not improve the residual
        let damp := max f1 (max (Float.abs step[0] / f100) (Float.abs step[1] / f100))
        let mut scale := f1 / damp
        let mut next := sr
        for _ in [0:12] do
          next := #v[max f0 (sr[0] + step[0] * scale), max (if solveStraight then f0 else f20) (sr[1] + step[1] * scale)]   -- keep the unknowns physical
          if norm (error next) < norm e0 then break
          scale := scale * half
        sr := next
      let e := error sr
      let s := sr[0]; let R := radiusOf sr[1]; let arc := arcFor s R
      let els := setTangent (elsFor sr[0] sr[1]) (els0.size - 1) branchTangent
      as := as.set name { a with divergesFrom := some { div with chainage := s }, elements := els.toList }
      IO.println s!"{name} end: diverge at {fixed s 1} m, {if solveStraight then s!"straight {fixed sr[1] 1} m, " else ""}R {fixed R 1} m, arc {fixed arc 3} m, tangent {fixed branchTangent 0} m -> residual lateral {e[0]} m, along {e[1]} m (bearing {e[2]}°)"
  return as

-- --- the station: the band centred over the combined corridor, on straight track ---

def fitStation (ctx : Ctx) (as : Alignments) : IO Alignments := do
  -- a station with no corridor to fit to is just a place on the line
  let some station := ctx.c.stations.find? (·.over.isSome) | return as
  let some over := station.over | return as
  let roads ← loadOsm (ctx.c.path "osm_roads.json")
  let toXY := ctx.fr.toXY; let trackSpacing := ctx.c.trackSpacing
  let osm := ctx.osm; let waySegments := waySegments ctx.fr; let traceA := traceA ctx.fr
  let a := as.get ctx.c.main
  let E := a.elements.toArray
  let csx := waySegments osm over.way
  let bqe : Array Seg := roads.order.foldl (fun acc id =>
    let w := roads.way id
    if w.tag "name" == some over.road then acc ++ waySegments roads id else acc) #[]
  let extra := (over.tracks - a.tracks).toFloat
  let bandOffset := -extra / f2 * trackSpacing        -- the six-track centre is right (east) of the main line's centre
  let (_, branch) := (as.branchOf ctx.c.main).get!
  let div := branch.divergesFrom.get!
  -- the combined corridor at a point of the alignment: the centre between the CSX track and the
  -- BQE's median, the nearest point of the CSX track, and the CSX bearing (turned our way)
  let corridorAt (x y brg : Float) : Corridor :=
    let c := nearestOn csx x y
    let near := (bqe.map fun sg => nearestOn #[sg] x y).qsort (·.dist < ·.dist)
    let q1 := near[0]!.point; let q2 := near[1]!.point
    let qb : XY := ⟨(q1.x + q2.x) / f2, (q1.y + q2.y) / f2⟩
    let bc := if Float.abs (turnBetween c.bearing brg) > deg90 then fmod (c.bearing + deg180) deg360 else c.bearing
    ⟨⟨(c.point.x + qb.x) / f2, (c.point.y + qb.y) / f2⟩, c.point, bc⟩
  let traceWith (els : Array Element) : Array Pt := traceA a els
  let c1 := curveOf E 1; let R1 := c1.radius; let ls1 := c1.spiral; let arc1init := c1.arc
  -- 1) the first curve: four tracks centred over the CSX track and parallel to it at the divergence
  let arc1For (target : Float) : Float := radians (Float.abs (turnBetween a.bearing target)) * Float.abs R1 - ls1
  let mut t1 := tangentOf E 0; let mut arc1 := arc1init
  let sDiv := div.chainage
  let mut cb := f0
  for _ in [0:6] do
    let pts := traceWith (setTangent (setArc (setTangent E 0 t1) 1 arc1) 2 f3000)
    let p := pointAt pts sDiv
    cb := (corridorAt p.x p.y p.bearing).bearing
    arc1 := arc1For cb
    let arc1' := arc1
    let lat1 (t : Float) : Float :=
      let pts := traceWith (setTangent (setArc (setTangent E 0 t) 1 arc1') 2 f3000)
      let p := pointAt pts sDiv
      lateral p.x p.y p.bearing (corridorAt p.x p.y p.bearing).csx
    match bisect lat1 f20 f2000 with
    | some t => t1 := t
    | none => throw (IO.userError "no first tangent length puts the four tracks over the CSX track")
  let pts := traceWith (setTangent (setArc (setTangent E 0 t1) 1 arc1) 2 f3000)
  let brg := (pointAt pts sDiv).bearing
  IO.println s!"first curve: tangent {fixed t1 3} m, arc {fixed arc1 3} m -> over the CSX at the divergence (chainage {fixed sDiv 0} m), bearing {fixed brg 3}° = CSX {fixed cb 3}°"
  -- 2) the bend: starts `bendAfterDivergence` past the divergence, turns by the skew
  let sCurve1End := t1 + f2 * ls1 + arc1
  let t2 := sDiv + station.bendAfterDivergence - sCurve1End
  if t2 <= f0 then throw (IO.userError "the bend would start before the first curve ends")
  let c2 := curveOf E 3; let R2 := c2.radius; let ls2 := c2.spiral
  -- 3) the station tangent: the bend's arc (its angle) so that the six-track centre is over the
  --    combined corridor at the station centre; then the tangent's length so the platform is straight
  let stationState (arc2 : Float) (t4 : Float := f3000) : StationState :=
    let pts := traceWith (setTangent (setArc (setTangent (setArc (setTangent E 0 t1) 1 arc1) 2 t2) 3 arc2) 4 t4)
    let sSt := (chainageOf pts (toXY station.near)).s
    ⟨pts, sSt, pointAt pts sSt⟩
  let latStation (arc2 : Float) : Float :=
    let p := (stationState arc2).pose
    lateral p.x p.y p.bearing (corridorAt p.x p.y p.bearing).centre - bandOffset
  let arc2 ← match bisect latStation f1 f1500 with
    | some v => pure v
    | none => throw (IO.userError "no bend angle up to (1500 m + spirals)/R centres the band at the station")
  let st := stationState arc2; let sSt := st.s; let p := st.pose; let brg := p.bearing
  let cor := corridorAt p.x p.y p.bearing; let cb2 := cor.bearing
  let off := lateral p.x p.y p.bearing cor.centre - bandOffset
  let sTan4 := sCurve1End + t2 + f2 * ls2 + arc2
  let mut t4 := (sSt + station.length / f2 + station.tangentMargin) - sTan4
  if t4 < station.length + f2 * station.tangentMargin then
    let shortfall := station.length + f2 * station.tangentMargin - t4
    IO.println s!"NOTE: the platform does not fit between the bend and the station centre: it needs the station centre {fixed shortfall 0} m further north (bend ends at chainage {fixed sTan4 0} m)"
    t4 := station.length + f2 * station.tangentMargin
  IO.println s!"bend: R {shortest R2 3} m, arc {fixed arc2 3} m starting at chainage {fixed (sCurve1End + t2) 0} m; station at {fixed sSt 0} m, bearing {fixed brg 3}° (skew {if turnBetween brg cb2 >= f0 then "+" else ""}{fixed (turnBetween brg cb2) 2}°); combined-corridor centre is {if off >= f0 then "+" else ""}{fixed off 2} m left of the six-track centre"
  let E := setTangent (setArc (setTangent (setArc (setTangent E 0 t1) 1 arc1) 2 t2) 3 arc2) 4 t4
  -- the curve after the station lands on the IND line under Broadway: its angle is the
  -- difference of bearings, and the station tangent's length (beyond the platform minimum)
  -- slides where it lands: bisect the extra length for lateral = 0
  let ind : Array Seg := osm.order.foldl (fun acc id =>
    let w := osm.way id
    if w.tag "railway" == some "subway" && (((w.tag "name").getD "").splitOn "Queens Boulevard").length > 1 then acc ++ waySegments osm id else acc) #[]
  let cA0 := curveOf E 5; let RA0 := Float.abs cA0.radius; let lsA := cA0.spiral
  let afterA (extra : Float) (RA : Float) : Landing :=
    let els := setTangent E 4 (t4 + extra)
    let pre := trace (toXY a.start) a.bearing (els.toList.take 5); let p := pre.back!
    let wb := (nearestOn ind p.x p.y).bearing
    let wb := if Float.abs (turnBetween wb p.bearing) > deg90 then fmod (wb + deg180) deg360 else wb
    let turn := turnBetween p.bearing wb
    let cA : Element := .curve (if turn > f0 then RA else -RA) lsA (max f0 (radians (Float.abs turn) * RA - lsA))
    let els := els.set! 5 cA
    let pts := trace (toXY a.start) a.bearing (els.toList.take 6); let q := pts.back!
    ⟨lateral q.x q.y q.bearing (nearestOn ind q.x q.y).point, cA, wb⟩
  let mut RA := RA0
  let mut extra := f0
  match bisect (fun e => (afterA e RA0).lateral) (-station.tangentMargin) f1500 with
  | some e => extra := e
  | none =>
    -- even the shortest tangent overshoots the line: a tighter curve instead (bisect its radius)
    extra := -station.tangentMargin
    match bisect (fun R => (afterA extra R).lateral) f250 RA0 with
    | some R => RA := R
    | none => throw (IO.userError "neither the station tangent's length nor the curve's radius (down to 250 m) lands the curve on the IND line")
  let landing := afterA extra RA; let latInd := landing.lateral; let cA := landing.curve; let wbA := landing.wayBearing
  let E := (setTangent E 4 (t4 + extra)).set! 5 cA
  let cAc := (cA.curve?).getD ⟨f0, f0, f0⟩; let rA := cAc.radius; let arcA := cAc.arc
  IO.println s!"up to Broadway: station tangent {fixed t4 0}+{fixed extra 0} m, curve R {fixed (Float.abs rA) 0} m arc {fixed arcA 1} m onto the IND line (bearing {fixed wbA 1}°), lateral {latInd} m"
  return as.set ctx.c.main { a with elements := E.toList }

-- --- end tie of a through alignment ---

def fitThroughEndTies (ctx : Ctx) (as : Alignments) : IO Alignments := do
  let toXY := ctx.fr.toXY; let traceA := traceA ctx.fr
  let mut as := as
  for (name, a) in as do
    if a.divergesFrom.isSome || a.ties.«end».isEmpty then continue
    let (track, tie) := reference a.ties.«end»
    let node := tie.node.get!
    -- the final tangent is solved afresh (a stale fit could otherwise be traced or, if negative, dropped)
    let E := setTangent a.elements.toArray (a.elements.length - 1) f0
    -- the reference track's offset from the centreline; landing it `offset` left of the way is
    -- landing a track that much further right on the way
    let d := trackOffset ctx as name track - tie.offset
    let n := toXY node
    -- The junction curve's angle is fixed by the bearings before and after it (Broadway's and
    -- the tie way's), so its arc follows from its design radius; the Broadway straight's length
    -- sets where the curve starts and so the sideways landing: bisect it for lateral = 0.
    let cj := curveOf E (E.size - 2); let ls := cj.spiral; let R := Float.abs cj.radius
    let traceFor (tB : Float) : Junction :=
      let els := setTangent E (E.size - 3) tB
      let pre := trace (toXY a.start) a.bearing (els.toList.take (E.size - 2)); let brgIn := pre.back!.bearing
      let wb := wayDirectionAt ctx tie.way node (fmod (brgIn - 45.0) deg360) false
      let turn := turnBetween brgIn wb
      let els := els.set! (E.size - 2) (.curve (if turn > f0 then R else -R) ls (max f0 (radians (Float.abs turn) * R - ls)))
      ⟨traceA a els, els, turn, brgIn, wb⟩
    let latErr (tB : Float) : Float :=
      let p := (traceFor tB).pts.back!
      let theta := radians (deg90 - p.bearing)
      let tx := p.x - d * Float.sin theta; let ty := p.y + d * Float.cos theta
      (n.y - ty) * Float.cos theta - (n.x - tx) * Float.sin theta
    let tB ← match bisect latErr f1 f20000 with
      | some v => pure v
      | none => throw (IO.userError s!"{name}: no Broadway straight between 1 and 20000 m lands on the tie")
    let jn := traceFor tB; let els := jn.els; let turn := jn.turn; let brgIn := jn.brgIn; let wb := jn.wb
    let p := jn.pts.back!
    let theta := radians (deg90 - p.bearing); let ux := Float.cos theta; let uy := Float.sin theta
    let tx := p.x - d * Float.sin theta; let ty := p.y + d * Float.cos theta
    let els := setTangent els (E.size - 1) (tangentOf els (E.size - 1) + (n.x - tx) * ux + (n.y - ty) * uy)
    let arc := (curveOf els (E.size - 2)).arc
    as := as.set name { a with elements := els.toList }
    IO.println s!"{name} end: Broadway straight {fixed tB 0} m, then turns {if turn >= f0 then "+" else ""}{fixed turn 1}° from {fixed brgIn 1}° to {fixed wb 1}° at R {fixed R 0} m (arc {fixed arc 1} m); final tangent {fixed (tangentOf els (E.size - 1)) 1} m; residual lateral {latErr tB} m"
  return as

def run (c : Crayon) : IO Unit := do
  let ctx ← Ctx.load c
  let mut as ← loadAlignments c.alignments (c.path "fit.json")
  as ← fitStartTies ctx as
  as ← fitEndTies ctx as          -- the branch, against the current main line
  as ← fitStation ctx as          -- the corridor, bend, station and Broadway, given where the branch diverges
  as ← fitThroughEndTies ctx as   -- the main line into Sunnyside Junction
  as ← fitEndTies ctx as          -- the branch again, against the final main line
  writeFit c.alignments (c.path "fit.json") as

end Crayon.Fit
