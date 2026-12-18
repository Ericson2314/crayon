import Crayon.Spec
/-! Rendering the design as GeoJSON in OpenRailwayMap's overlay format: one way per track (with
the ladder of tails into the existing tracks at Harold), the station and platforms, the kept
stubs of removed tie ways, the loose fix-ups, and the existing features removed. Writes
lirr_reroute.geojson. -/
namespace Crayon.Export
open Crayon

abbrev Line := Array XY

-- --- station: platforms in Woodside's pattern, and the track spacing that makes room for them ---

def trackOffsetBase (ctx : Ctx) (as : Alignments) (n : Nat) (main : RAlignment) : Float :=
  let trackSpacing := ctx.c.trackSpacing
  let o := offsets trackSpacing main.tracks
  if n <= main.tracks then o[n - 1]!
  else
    let side := match as.branchOf ctx.c.main with
      | some (_, b) => (match b.divergesFrom with | some d => if d.side == .right then -f1 else f1 | none => 1.0)
      | none => 1.0
    side * ((main.tracks - 1).toFloat / 2.0 * trackSpacing + (n - main.tracks).toFloat * trackSpacing)

/-- extra lateral offset per track through a station (left positive), for island platforms -/
def stationShifts (ctx : Ctx) (as : Alignments) (station : Station) : List (Nat × Float) := Id.run do
  let main := as.get ctx.c.main
  let mut shifts : List (Nat × Float) := []
  for pf in station.platforms do
    match pf.between with
    | none => continue
    | some (a, b) =>
      let need := pf.width + 2.0 * station.edgeGap
      let oa := trackOffsetBase ctx as a main; let ob := trackOffsetBase ctx as b main
      let gap := Float.abs (oa - ob)
      if gap < need then   -- move track b (and everything beyond it on that side) outwards
        let direction := if ob > oa then 1.0 else -1.0
        let total := main.tracks + (((as.branchOf ctx.c.main).map (·.2.tracks)).getD 0)
        for n in [1:total + 1] do
          let on := trackOffsetBase ctx as n main
          if (on - oa) * direction >= (ob - oa) * direction - 1e-9 && n != a then
            let cur := ((shifts.find? (·.1 == n)).map (·.2)).getD 0.0
            shifts := (n, cur + direction * (need - gap)) :: shifts.filter (·.1 != n)
  return shifts.reverse

/-- every station's shifts, by station name -/
abbrev Shifts := List (String × List (Nat × Float))

def allShifts (ctx : Ctx) (as : Alignments) : Shifts :=
  ctx.c.stations.map fun st => (st.name, stationShifts ctx as st)

def stationShift (shifts : List (Nat × Float)) (n : Nat) : Float :=
  ((shifts.find? (·.1 == n)).map (·.2)).getD 0.0

/-- 0 outside the station, 1 on the platforms, cosine ramps over `taper` before and after -/
def stationTaper (station : Station) (ss : Float) (s : Float) : Float :=
  let halfL := station.length / f2; let tp := station.taper; let ds := Float.abs (s - ss)
  if ds <= halfL then f1
  else if ds >= halfL + tp then f0
  else half * (f1 + Float.cos (pi * (ds - halfL) / tp))

/-- the stations' centre chainages on an alignment, by station name -/
abbrev StationS := List (String × Float)

/-- track `n`'s extra offset at chainage `s`, summed over the alignment's stations -/
def stationsShift (ctx : Ctx) (shifts : Shifts) (ss : StationS) (n : Nat) (s : Float) : Float :=
  ss.foldl (fun acc (name, cs) =>
    match ctx.c.stations.find? (·.name == name) with
    | some st => acc + stationShift (((shifts.find? (·.1 == name)).map (·.2)).getD []) n * stationTaper st cs s
    | none => acc) f0

def offsetProfile (points : Array Pt) (dOfS : Float → Float) : Line :=
  points.zipIdx.map fun (p, k) => p.offsetBy (dOfS (k.toFloat * STEP))

structure Traced where
  traced : List (String × Array Pt) := []
  tracks : List (String × List (Nat × Line)) := []   -- per alignment: (track number, polyline)
  stationS : List (String × StationS) := []   -- per alignment: its stations' centre chainages

def Traced.tracksOf (t : Traced) (name : String) : List (Nat × Line) :=
  ((t.tracks.find? (·.1 == name)).map (·.2)).getD []

def Traced.setTracks (t : Traced) (name : String) (ls : List (Nat × Line)) : Traced :=
  { t with tracks := t.tracks.map fun (n, l) => if n == name then (n, ls) else (n, l) }

def fmtLonLat (p : LonLat) : String := s!"[{shortest p.lon 8}, {shortest p.lat 8}]"

/-- trace every alignment (through ones first, then those diverging from them) and lay out its tracks -/
def traceAll (ctx : Ctx) (as : Alignments) (shifts : Shifts) : IO Traced := do
  let toXY := ctx.fr.toXY; let toLonLat := ctx.fr.toLonLat
  let trackSpacing := ctx.c.trackSpacing; let offsets := offsets trackSpacing; let osm := ctx.osm
  let mut t : Traced := {}
  let order := as.filter (·.2.divergesFrom.isNone) ++ as.filter (·.2.divergesFrom.isSome)
  for (name, a) in order do
    let mut pts : Array Pt := #[]
    match a.divergesFrom with
    | none =>
      pts := trace (toXY a.start) a.bearing a.elements
      t := { t with traced := t.traced ++ [(name, pts)] }
      let ss : StationS := (ctx.c.stations.filter (·.on == name)).map fun st => (st.name, (chainageOf pts (toXY st.near)).s)
      t := { t with stationS := t.stationS ++ [(name, ss)] }
      let lines := (offsets a.tracks).zipIdx.map fun (d, n) =>
        (n + 1, offsetProfile pts fun s => d + stationsShift ctx shifts ss (n + 1) s)
      t := { t with tracks := t.tracks ++ [(name, lines)] }
    | some div =>
      let parent := as.get div.alignment
      let ppts := ((t.traced.find? (·.1 == div.alignment)).map (·.2)).getD #[]
      let s := div.chainage
      let i := (Float.round (s / STEP)).toUInt64.toNat
      let p := pointAt ppts s
      let bearing := if div.reverse then fmod (p.bearing + deg180) deg360 else p.bearing
      pts := trace p.xy bearing a.elements
      t := { t with traced := t.traced ++ [(name, pts)] }
      -- the branch's own tracks: numbered beyond the parent's, so they lie outside its
      -- outermost track on the given side; from the parent's end (Harold) to the divergence
      -- they run parallel to the parent alignment, then follow the branch's own elements.
      -- Positive offsets are to the left of the direction of travel.
      let outer := (parent.tracks - 1).toFloat / 2.0 * trackSpacing
      let side := if div.side == .right then -f1 else f1
      let sign := if div.reverse then -f1 else f1
      -- the parent's stations, where the branch's tracks run beside it
      let ss : StationS := ((t.stationS.find? (·.1 == div.alignment)).map (·.2)).getD []
      let mut lines : List (Nat × Line) := []
      for k in [0:div.tracks] do
        let d := side * (outer + (k + 1).toFloat * trackSpacing)
        -- through the station the pair moves outwards to make room for the island platform
        let num := parent.tracks + k + 1
        let own := offset pts (sign * d)
        if div.fromStart then
          -- beside the parent from its start to the divergence, then on
          let parallel := offsetProfile (ppts.extract 0 (i + 1)) fun s => d + stationsShift ctx shifts ss num s
          lines := lines ++ [(num, parallel ++ own.extract 1 own.size)]
        else
          -- beside the parent from its end back to the divergence, then the branch's own way
          let parallel := offsetProfile (ppts.extract i ppts.size) fun s => d + stationsShift ctx shifts ss num (s + i.toFloat * STEP)
          lines := lines ++ [(num, parallel.reverse ++ own.extract 1 own.size)]
      t := { t with tracks := t.tracks ++ [(name, lines)] }
      IO.println s!"{name}: diverges from {div.alignment} at chainage {fixed s 0} m, bearing {fixed bearing 1}°"
    let last := pts.back!
    IO.println s!"{name}: length {fixed (pts.size.toFloat * STEP) 0} m, end bearing {fixed last.bearing 1}°, minimum radius {fixed (minRadius a.elements) 0} m, end at {fmtLonLat (toLonLat last.xy)}"
  return t

-- --- tails: at a through alignment's end tie, tracks with their own node leave the band on a
--     curve + tangent onto their own way (the ladder into the existing tracks)

def halfM : Float := 0.5
def thetaLo : Float := -60.0
def thetaHi : Float := 60.0
def gridStep : Float := 0.5
def minStraight : Float := 25.0
def crossTolerance : Float := -0.3
def landTolerance : Float := 0.3
def sameWayTolerance : Float := 6.0
def tiny : Float := 1e-9

/-- a tail found: the band kept up to the leaving point, the reverse curve, the straight run
from its end to the node, the radius, and how many points before the band's end it leaves -/
structure TailLanding where
  base : Line
  curve : Array Pt
  along : Float
  radius : Float
  nb : Nat

/-- a guided tail found: as `TailLanding`, but landing at index `j` of the guide line -/
structure GuideLanding where
  base : Line
  curve : Array Pt
  j : Nat
  radius : Float
  nb : Nat

/-- a curve built for a guide point's tangent, and where along that tangent it ends -/
structure CurveEnd where
  curve : Array Pt
  along : Float

/-- radii a tail tries, gentlest first; a gentler curve wins over a later start -/
def RADII : List Float := [3000.0, 2000.0, 1500.0, 1000.0, 700.0, 500.0, 350.0, 250.0]

/-- a curve turning bY `angle` degrees at radius R: spirals of `spiral` metres, or two shorter
spirals when the angle is too small for them -/
def curveOf (spiral : Float) (angle R : Float) : List Element :=
  if Float.abs angle < tiny then []
  else
    let Rr := if angle > f0 then R else -R
    let arc := radians (Float.abs angle) * R - spiral
    if arc <= f0 then [.curve Rr (radians (Float.abs angle) * R) f0]   -- two spirals of length sp turn sp/R together
    else [.curve Rr spiral arc]

def lineBearingEnd (l : Line) : Float :=
  segmentBearingXY l[l.size - 2]! l[l.size - 1]!

/-- replace the end of `points` (a track polyline) with a reverse curve and a tangent that end
exactly on `node` along `way`. The tail starts as late as possible (but at least `leave`
metres before the end of `points`): the track stays parallel to its neighbours in the band
until it has to leave, and leaves on the gentlest radius that still works; only if no start
point works does the radius tighten. -/
def tail (ctx : Ctx) (as : Alignments) (points : Line) (node : LonLat) (way : Nat)
    (spiral : Float := 40.0) (nBack : Option Nat := none) (leave : Float := 0.0) : IO Line := do
  let main := ctx.c.main; let toXY := ctx.fr.toXY
  let osm := ctx.osm
  let target := toXY node
  let ⟨nx, ny⟩ := target
  let wpts := (osm.wayNodes way).map toXY
  let k := argmin wpts (dist · target)
  let wb0 := if k > 0 then segmentBearingXY wpts[k - 1]! wpts[k]! else segmentBearingXY wpts[k]! wpts[k + 1]!
  let tFinal := match (as.get main).elements.getLast? with | some (.tangent t) => t | _ => f0
  let maxBack := nBack.getD (truncNat (tFinal / STEP))
  -- leave the band nb points before its end, radius R
  let attempt (nb : Nat) (R : Float) : Option TailLanding := Id.run do
    let base := if nb < points.size then points.extract 0 (points.size - nb) else points.extract 0 1
    if base.size < 2 then return none
    let ⟨bx, bY⟩ := base.back!; let ⟨ax, ay⟩ := base[base.size - 2]!
    let start : XY := ⟨bx, bY⟩
    let brg := segmentBearingXY ⟨ax, ay⟩ start
    let wb := if Float.abs (turnBetween wb0 brg) <= deg90 then wb0 else fmod (wb0 + deg180) deg360
    let turn := turnBetween brg wb
    let traceTail (theta : Float) : Array Pt := trace start brg (curveOf spiral theta R ++ curveOf spiral (turn - theta) R)
    let latErr (theta : Float) : Float :=
      let p := (traceTail theta).back!
      lateral p.x p.y p.bearing target
    match bisect latErr thetaLo thetaHi with
    | none => return none
    | some theta =>
      let pts := traceTail theta; let p := pts.back!
      let alongD := along p.x p.y p.bearing target
      if alongD < minStraight then return none
      return some ⟨base, pts, alongD, R, nb⟩
  let mut best : Option TailLanding := none
  match nBack with
  | some nb =>
    for R in RADII do
      if best.isNone then best := attempt nb R
  | none =>
    for R in RADII do
      if best.isSome then break
      let mut nb := max 5 (truncNat (leave / STEP))
      while nb <= maxBack do      -- the latest start first, in 10 m steps
        best := attempt nb R
        if best.isSome then break
        nb := nb + 5
  match best with
  | none =>
    IO.println s!"  tail to way {way}: no reverse curve lands on the node; straight extension instead"
    return points.push ⟨nx, ny⟩
  | some ⟨base, pts, alongD, R, nb⟩ =>
    let p := pts.back!; let theta := radians (deg90 - p.bearing)
    let ux := Float.cos theta; let uy := Float.sin theta
    let n := truncNat (alongD / STEP)
    let tangent : Line := ((List.range n).drop 1 |>.map fun j => (⟨p.x + ux * j.toFloat * STEP, p.y + uy * j.toFloat * STEP⟩ : XY)).toArray.push ⟨nx, ny⟩
    IO.println s!"  tail to way {way}: leaves the band {fixed (nb.toFloat * STEP) 0} m before its end, reverse curve at R {fixed R 0} m, then {fixed alongD 0} m straight to the node"
    return base ++ (pts.extract 1 pts.size).map Pt.xy ++ tangent

/-- the nodes of existing ways joined end to end, each flipped as needed to meet the previous -/
def chainWays (ctx : Ctx) (ways : List Nat) : Array LonLat := Id.run do
  let toXY := ctx.fr.toXY; let osm := ctx.osm
  let mut chain : Array LonLat := #[]
  for wid in ways do
    let mut w := osm.wayNodes wid
    if chain.size > 0 && dist (toXY chain.back!) (toXY w[0]!) > dist (toXY chain.back!) (toXY w.back!) then w := w.reverse
    chain := chain ++ (if chain.size > 0 then w.extract 1 w.size else w)
  return chain

/-- the polyline with points every `step` metres -/
def densify (pts : Line) (step : Float := STEP) : Line := Id.run do
  let mut out : Line := #[pts[0]!]
  for i in [0:pts.size - 1] do
    let ⟨ax, ay⟩ := pts[i]!; let ⟨bx, bY⟩ := pts[i + 1]!
    let n := max (truncNat (dist ⟨ax, ay⟩ ⟨bx, bY⟩ / step)) 1
    for t in [1:n + 1] do
      out := out.push ⟨ax + (bx - ax) * t.toFloat / n.toFloat, ay + (bY - ay) * t.toFloat / n.toFloat⟩
  return out

def bearingAt (g : Line) (j : Nat) : Float :=
  segmentBearingXY g[j - 1 |>.max 0 |> fun i => if j == 0 then 0 else i]! g[min (j + 1) (g.size - 1)]!

/-- signed offset of (x, y) from g's local line at point j (left positive) -/
def lateralAt (g : Line) (j : Nat) (x y : Float) : Float :=
  let th := radians (deg90 - bearingAt g j); let g := g[j]!
  (y - g.y) * Float.cos th - (x - g.x) * Float.sin th

/-- like `tail`, but the track first swings onto a line parallel to `guideWays` (existing tracks),
at the offset the node has from them, and follows that line in; `tail` then makes the last
metres land exactly on the node. -/
def beside (ctx : Ctx) (as : Alignments) (points : Line) (node : LonLat) (way : Nat) (guideWays : List Nat)
    (spiral : Float := 40.0) (leave : Float := 0.0) : IO Line := do
  let main := ctx.c.main; let toXY := ctx.fr.toXY
  let osm := ctx.osm
  let target := toXY node
  let ⟨nx, ny⟩ := target
  let mut guide := densify ((chainWays ctx guideWays).map toXY)
  let mut k := argmin guide (dist · target)
  if k.toFloat < guide.size.toFloat / f2 then guide := guide.reverse; k := guide.size - 1 - k   -- run it towards the node
  guide := guide.extract 0 (k + 1)
  let off := lateralAt guide (guide.size - 1) nx ny
  let guide' := guide
  let shifted : Line := guide'.zipIdx.map fun (g, j) =>     -- the guide shifted sideways by the node's offset
    let th := radians (deg90 - bearingAt guide' j)
    ⟨g.x - off * Float.sin th, g.y + off * Float.cos th⟩
  -- only the stretch of the guide that runs roughly the band's way counts: where it bends off
  -- (the NEC turning for Hell Gate) it is no target
  let bandBrg := lineBearingEnd points
  let first := ((List.range shifted.size).find? fun j => Float.abs (turnBetween (bearingAt shifted j) bandBrg) <= sameWayTolerance).getD 0
  let line := shifted.extract first shifted.size
  let nearest (x y : Float) : Nat := let q : XY := ⟨x, y⟩; argmin line (dist · q)
  let tFinal := match (as.get main).elements.getLast? with | some (.tangent t) => t | _ => f0
  let maxBack := truncNat ((tFinal + 300.0) / STEP)   -- may start within the end of the curve before the final tangent
  -- leave the band nb points before its end: a reverse curve at radius R that lands tangentially
  -- on the line at some point, staying on the band's side of it throughout
  let attempt (nb : Nat) (R : Float) : Option GuideLanding := Id.run do
    let base := points.extract 0 (points.size - nb)
    if base.size < 2 then return none
    let ⟨bx, bY⟩ := base.back!; let ⟨ax, ay⟩ := base[base.size - 2]!
    let start : XY := ⟨bx, bY⟩
    let brg := segmentBearingXY ⟨ax, ay⟩ start
    let side := if lateralAt line (nearest bx bY) bx bY > f0 then f1 else -f1   -- which side of the line the band is on
    -- the curve landing parallel to the line's tangent at point j: (its points, the signed
    -- distance along that tangent from line[j] to where the curve ends)
    let curveTo (j : Nat) : Option CurveEnd := Id.run do
      let wb := bearingAt line j; let turn := turnBetween brg wb
      let th := radians (deg90 - wb); let g := line[j]!
      let cosTh := Float.cos th; let sinTh := Float.sin th
      let traceTail (theta : Float) : Array Pt := trace start brg (curveOf spiral theta R ++ curveOf spiral (turn - theta) R)
      let lat (theta : Float) : Float :=
        let p := (traceTail theta).back!
        (p.y - g.y) * cosTh - (p.x - g.x) * sinTh
      let grid := (List.range 241).map fun i => thetaLo + gridStep * i.toFloat
      let vals := grid.map lat
      for ((a, b), (fa, fb)) in (grid.zip (grid.drop 1)).zip (vals.zip (vals.drop 1)) do
        if fa * fb > f0 then continue
        let mut lo := a; let mut hi := b; let mut flo := fa
        for _ in [0:40] do
          let mid := (lo + hi) / f2; let fm := lat mid
          if flo * fm <= f0 then hi := mid
          else lo := mid; flo := fm
        let cand := traceTail ((lo + hi) / f2)
        let every5 := (List.range cand.size).filter (· % 5 == 0) |>.map (cand[·]!)
        let worst := fmin (every5.map fun p => side * lateralAt line (nearest p.x p.y) p.x p.y) f0
        if worst < crossTolerance then continue   -- crosses the line
        let p := cand.back!
        return some ⟨cand, (p.x - g.x) * cosTh + (p.y - g.y) * sinTh⟩
      return none
    -- the landing point: where the curve built for line[j]'s tangent ends at line[j] itself
    let mut prev : Option CurveEnd := none
    let mut j := 0
    while j + 15 < line.size do
      match curveTo j with
      | none => prev := none
      | some ⟨cand0, alongD⟩ =>
        let mut cand := cand0
        match prev with
        | some ⟨pc, pa⟩ =>
          if pa * alongD <= f0 then
            cand := if Float.abs alongD <= Float.abs pa then cand else pc
            let p := cand.back!; let jj := nearest p.x p.y
            if Float.abs (lateralAt line jj p.x p.y) <= landTolerance && jj + 15 < line.size then return some ⟨base, cand, jj, R, nb⟩
        | none => pure ()
        prev := some ⟨cand, alongD⟩
      j := j + 5
    return none
  let mut best : Option GuideLanding := none
  for R in RADII do
    if best.isSome then break
    let mut nb := max 5 (truncNat (leave / STEP))
    while nb <= maxBack do
      best := attempt nb R
      if best.isSome then break
      nb := nb + 5
  match best with
  | none =>
    IO.println s!"  beside {guideWays}: no reverse curve reaches the guide; plain tail instead"
    tail ctx as points node way spiral none leave
  | some ⟨base, pts, j, R, nb⟩ =>
    IO.println s!"  tail to way {way}: leaves the band {fixed (nb.toFloat * STEP) 0} m before its end, reverse curve at R {fixed R 0} m onto a line {if off >= 0.0 then "+" else ""}{fixed off 1} m beside {guideWays}, then follows it {fixed ((line.size - 1 - j).toFloat * STEP) 0} m"
    tail ctx as (base ++ (pts.extract 1 pts.size).map Pt.xy ++ line.extract (j + 1) line.size) node way spiral

/-- the ladder: every end tie of the main line with `tail` gets its tail -/
def applyTails (ctx : Ctx) (as : Alignments) (t : Traced) : IO Traced := do
  let mut t := t
  let mainName := ctx.c.main
  let main := as.get mainName
  for (n, tie) in main.ties.«end» do
    if !tie.tail then continue
    let node := tie.node.getD ⟨0.0, 0.0⟩
    let owner := if n <= main.tracks then mainName else ((as.find? (·.1 != mainName)).map (·.1)).getD mainName
    let lines := t.tracksOf owner
    let mut newLines : List (Nat × Line) := []
    for (num, line) in lines do
      if num != n then newLines := newLines ++ [(num, line)]; continue
      let fitLine (l : Line) : IO Line :=
        if tie.beside.isEmpty then tail ctx as l node tie.way 40.0 none tie.leave
        else beside ctx as l node tie.way tie.beside 40.0 tie.leave
      if owner == mainName then newLines := newLines ++ [(num, ← fitLine line)]
      else newLines := newLines ++ [(num, (← fitLine line.reverse).reverse)]   -- a connection's track runs the other way
    t := t.setTracks owner newLines
  return t

-- --- features ---

def coord (fr : Frame) (p : XY) : J := let ll := fr.toLonLat p; J.arr [J.float ll.lon 8, J.float ll.lat 8]
def coordLL (p : LonLat) : J := J.arr [J.float p.lon 8, J.float p.lat 8]

/-- an alignment's kind: its own, or the crayon's -/
def kindOf (ctx : Ctx) (as : Alignments) (name : String) : Kind :=
  ((as.find? (·.1 == name)).bind (·.2.kind)).getD ctx.c.kind

/-- how the map tells the kinds apart: a track's `feature` and `usage` (a subway has none),
and a station's `station` -/
def _root_.Crayon.Kind.track : Kind → List (String × J)
  | .rail => [("feature", .str "rail"), ("usage", .str "main")]
  | .subway => [("feature", .str "subway")]
  | .lightRail => [("feature", .str "light_rail"), ("usage", .str "main")]
  | .tram => [("feature", .str "tram")]
def _root_.Crayon.Kind.station : Kind → String
  | .rail => "train"
  | .subway => "subway"
  | .lightRail => "light_rail"
  | .tram => "tram"

/-- the properties the `railway_line_high` style keys on, for a new track. Drawn as built: the
style's "proposed" is a dotted line. -/
def proposedTrack (kind : Kind) (level : Level) : List (String × J) :=
  kind.track ++ [("state", .str "present"), ("highspeed", .bool false), ("crayon", .str "track")] ++
  (match level with
   | .tunnel => [("tunnel", .bool true)]
   | .bridge => [("bridge", .bool true)]
   | .surface => [])

/-- a GeoJSON feature, with the tile layer whose style draws it: OpenRailwayMap's overlay
format groups the features by tile layer -/
abbrev Feature := String × J

def feature (layer : String) (props : List (String × J)) (geometry : J) : Feature :=
  (layer, J.obj [("type", .str "Feature"), ("properties", .obj props), ("geometry", geometry)])

def lineString (coords : List J) : J := J.obj [("type", .str "LineString"), ("coordinates", .arr coords)]
def polygon (ring : List J) : J := J.obj [("type", .str "Polygon"), ("coordinates", .arr [.arr ring])]

/-- every other point, keeping the last -/
def thin (l : Line) : List XY :=
  let evens := (List.range l.size).filter (· % 2 == 0) |>.map (l[·]!)
  if l.size % 2 == 1 then evens else evens ++ [l.back!]

/-- a track's polyline cut where its alignment changes level: (points, level) pieces. The
change's chainage is found on the traced centreline; a track's points run at the same
chainage (tails and a branch's own run past the traced end fall into the last piece). -/
def levelPieces (ctx : Ctx) (as : Alignments) (t : Traced) (name : String) (line : Line) : List (Line × Level) := Id.run do
  let a := as.get name
  let ppts := ((t.traced.find? (·.1 == name)).map (·.2)).getD #[]
  let cuts := (a.levels.map fun (p, l) => ((chainageOf ppts (ctx.fr.toXY p)).index, l)).filter (fun (i, _) => 0 < i && i < line.size)
  let cuts := (cuts.toArray.qsort (·.1 < ·.1)).toList
  let mut pieces : List (Line × Level) := []
  let mut startAt := 0
  let mut level := ctx.c.level
  for (i, l) in cuts do
    pieces := pieces ++ [(line.extract startAt (i + 1), level)]   -- pieces share the point where the level changes
    startAt := i; level := l
  return pieces ++ [(line.extract startAt line.size, level)]

/-- a polyline's length in metres -/
def lineLength (l : Line) : Float :=
  (List.range (l.size - 1)).foldl (fun acc i => acc + dist l[i]! l[i + 1]!) f0

-- --- the trackside nodes: switches at the ties, buffer stops at the ends ---

/-- the existing nodes near the ties (`osm_nodes.json`, `crayon <name> fetch-platforms`): buffer
stops and switches -/
def existingNodes (ctx : Ctx) : IO (List Node) := do
  let path := ctx.c.path "osm_nodes.json"
  unless ← path.pathExists do return []
  let osm ← loadOsm path
  return osm.nodes.toList.map (·.2)

/-- each tie of the crayon's own (non-branch) alignments: the alignment, the tie, and where our
track ends there -/
def tieEnds (as : Alignments) (t : Traced) : List (String × RAlignment × Tie × XY) :=
  as.flatMap fun (name, a) =>
    if a.divergesFrom.isSome then [] else
    let lines := t.tracksOf name
    let at_ (atStart : Bool) (ties : List (Nat × Tie)) := ties.filterMap fun (n, tie) => do
      let (_, line) ← lines.find? (·.1 == n)
      guard (line.size > 0)
      return (name, a, tie, if atStart then line[0]! else line.back!)
    at_ true a.ties.start ++ (if a.switchAtEnd then [] else at_ false a.ties.«end»)

/-- does the existing track carry on past where ours meets it (a junction, so a switch), or
does ours extend its end (so its buffer stop goes)? It ends there if the point is at an end node
of the way and no other way of the extract, but those the overlay removes, goes on from that
node -/
def carriesOn (ctx : Ctx) (replaced : List Nat) (way : Nat) (p : XY) : Bool :=
  let toXY := ctx.fr.toXY
  let pts := ctx.osm.wayNodes way
  if pts.isEmpty then true else
  let atEnd (q : LonLat) := dist (toXY q) p < 3.0
  let endNode := if atEnd pts[0]! then some pts[0]! else if atEnd pts.back! then some pts.back! else none
  match endNode with
  | none => true
  | some q => ctx.osm.order.any fun id => id != way && !replaced.contains id &&
      ((ctx.osm.way id).geometry.any fun r => dist (toXY r) (toXY q) < 1.0)

/-- a buffer stop within 2.5 m of a point (less than the spacing of the tracks beside) -/
def bufferStopAt (ctx : Ctx) (nodes : List Node) (p : XY) : Bool :=
  nodes.any fun nd => nd.tags.contains ("railway", "buffer_stop") && dist (ctx.fr.toXY nd.pos) p < 2.5

/-- our track extends the existing one's end there: the way ends there with nothing going on,
or a buffer stop marks its end -/
def extendsTrack (ctx : Ctx) (replaced : List Nat) (nodes : List Node) (way : Nat) (p : XY) : Bool :=
  !carriesOn ctx replaced way p || bufferStopAt ctx nodes p

/-- a switch where our track joins or leaves an existing one that carries on (not where we
extend a track's end, nor on a track the overlay removes); and, for `switchAtEnd`, where the
alignment's turnout meets the track: at the end of its last curve. Drawn by the map's switch
layer, as an OSM `railway=switch` node is. -/
def switchFeatures (ctx : Ctx) (as : Alignments) (t : Traced) (replaced : List Nat) (nodes : List Node) : List Feature :=
  let sw (name : String) (p : XY) :=
    feature "standard_railway_switch_ref"
      [("railway", .str "switch"), ("type", .str "default"), ("crayon", .str "switch"), ("alignment", .str name)]
      (J.obj [("type", .str "Point"), ("coordinates", coord ctx.fr p)])
  let atTies := (tieEnds as t).filterMap fun (name, _, tie, p) =>
    if replaced.contains tie.way || extendsTrack ctx replaced nodes tie.way p then none else some (sw name p)
  let turnouts := as.filterMap fun (name, a) => do
    guard a.switchAtEnd
    let pts ← (t.traced.find? (·.1 == name)).map (·.2)
    let last := match a.elements.getLast? with | some (.tangent l) => l | _ => 0.0
    return sw name (pointAt pts ((pts.size - 1).toFloat * STEP - last)).xy
  atTies ++ turnouts

/-- buffer stops at the ends of our tracks that end there (see `bufferAtStart`), drawn as the
map's buffer stop symbol -/
def bufferFeatures (ctx : Ctx) (as : Alignments) (t : Traced) : List Feature :=
  let near (p : XY) (name : String) (start : Bool) := as.any fun (n, b) => n != name &&
    (t.tracksOf n).any fun (_, l) => l.size > 0 && dist (if start then l.back! else l[0]!) p < 5.0
  as.flatMap fun (name, a) =>
    if a.divergesFrom.isSome then [] else
    (t.tracksOf name).flatMap fun (_, line) =>
      if line.isEmpty then [] else
      let ends := [(true, line[0]!, a.bufferAtStart, a.ties.start.isEmpty),
                   (false, line.back!, a.bufferAtEnd, a.ties.«end».isEmpty)]
      ends.filterMap fun (start, p, flag, untied) =>
        if flag.getD (untied && !near p name start) then
          some (feature "points_of_interest"
            [("feature", .str "general/buffer_stop"), ("type", .str "train_protection"), ("minzoom", J.nat 16),
             ("railway", .str "buffer_stop"), ("crayon", .str "buffer_stop")]
            (J.obj [("type", .str "Point"), ("coordinates", coord ctx.fr p)]))
        else none

/-- the existing buffer stops where our track extends a track's end, or at the end of a track
the overlay removes: removed, from both layers the map draws them in -/
def endedBufferStops (ctx : Ctx) (as : Alignments) (t : Traced) (replaced : List Nat) (nodes : List Node) : List (String × TileId) :=
  let ends := (tieEnds as t).filter fun (_, _, tie, p) => extendsTrack ctx replaced nodes tie.way p
  -- and the buffer stops at the ends of the tracks the overlay removes
  let removedEnds := replaced.filterMap fun w => (ctx.osm.ways[w]?).bind fun way =>
    if way.geometry.isEmpty then none else some [way.geometry[0]!, way.geometry.back!]
  let gone (nd : Node) : Bool :=
    ends.any (fun (_, _, _, p) => dist (ctx.fr.toXY nd.pos) p < 2.5) ||
    removedEnds.any (·.any fun q => dist (ctx.fr.toXY q) (ctx.fr.toXY nd.pos) < 1.0)
  ((nodes.filter fun nd => nd.tags.contains ("railway", "buffer_stop") && gone nd).map (·.id)).eraseDups.flatMap fun id =>
    [("points_of_interest", .str s!"node-{id}"), ("railway_signals", .num id)]

-- --- track speeds ---

/-- the top speed of a kind of line, km/h, on straight track -/
def _root_.Crayon.Kind.topSpeed : Kind → Float
  | .rail => 160.0
  | .subway => 90.0
  | .lightRail => 90.0
  | .tram => 70.0

/-- the speed a curve of radius `R` metres allows, km/h: v = √(R (E + I) / 11.8) with cant E
150 mm and cant deficiency I 100 mm, the usual rule for standard gauge -/
def curveSpeed (R : Float) : Float := Float.sqrt (R * 250.0 / 11.8)

/-- the radius of the circle through three points (infinite if they are in line) -/
def circumradius (a b c : XY) : Float :=
  let ab := dist a b; let bc := dist b c; let ca := dist c a
  let cross := Float.abs ((b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x))
  if cross < 1e-9 then 1e9 else ab * bc * ca / (2.0 * cross)

/-- a track's speed at each of its points, km/h, rounded down to 5: its kind's top speed, or
the curve speed at that point (from the circle through the points 20 m either side) -/
def pointSpeeds (top : Float) (line : Line) : Array Float :=
  let k := 10   -- points either side: 20 m at the traced 2 m step
  (List.range line.size).toArray.map fun i =>
    let lo := if i >= k then i - k else 0
    let hi := min (line.size - 1) (i + k)
    let v := if lo == i || hi == i then top else min top (curveSpeed (circumradius line[lo]! line[i]! line[hi]!))
    Float.floor (v / 5.0) * 5.0

/-- a piece of track split where its speed changes: each run of one speed, runs under 40 m
merged into the slower neighbour, so the map's speed colours don't flicker -/
def speedPieces (top : Float) (line : Line) : List (Line × Float) := Id.run do
  if line.size < 2 then return [(line, top)]
  let v := pointSpeeds top line
  -- runs of equal speed: (start index, end index, speed)
  let mut runs : Array (Nat × Nat × Float) := #[]
  for i in [0:line.size] do
    match runs.back? with
    -- a new run starts at an even index (the cut is shared with the run before), so each piece
    -- thins (`thin`) to the same points as the uncut track would, and its ends stay as they were
    | some (s, _, sp) =>
      if sp == v[i]! || (i - 1) % 2 == 1 then runs := runs.pop.push (s, i, if sp == v[i]! then sp else min sp v[i]!)
      else runs := runs.push (i - 1, i, v[i]!)
    | none => runs := runs.push (0, 0, v[i]!)
  -- merge the short runs into the slower of their neighbours, until none is short
  let len (r : Nat × Nat × Float) : Float := lineLength (line.extract r.1 (r.2.1 + 1))
  let mut changed := true
  while changed && runs.size > 1 do
    changed := false
    for j in [0:runs.size] do
      let r := runs[j]!
      if len r < 40.0 then
        let into := if j == 0 then 1 else if j + 1 == runs.size then j - 1
          else if runs[j - 1]!.2.2 <= runs[j + 1]!.2.2 then j - 1 else j + 1
        let o := runs[into]!
        let merged := (min r.1 o.1, max r.2.1 o.2.1, min r.2.2 o.2.2)
        runs := (runs.set! into merged).eraseIdx! j
        changed := true
        break
  return runs.toList.map fun (s, e, sp) => (line.extract s (e + 1), sp)

def trackFeatures (ctx : Ctx) (as : Alignments) (t : Traced) : List Feature :=
  t.tracks.foldl (fun acc (name, lines) => acc ++ lines.foldl (fun acc (n, line) =>
    acc ++ (levelPieces ctx as t name line).flatMap fun (piece, level) =>
      (speedPieces (kindOf ctx as name).topSpeed piece).map fun (sp, speed) =>
      -- the style's bridge layers cull short ways by `way_length` at low zoom, so every piece says how long it is;
      -- the map's popup shows `speed_label`, not `maxspeed`
      feature "railway_line_high" (proposedTrack (kindOf ctx as name) level ++ [("alignment", .str name), ("track", J.nat n),
          ("maxspeed", J.float speed 0), ("speed_label", .str (toString speed.toUInt64)),
          ("way_length", J.float (lineLength sp) 1)])
        (lineString ((thin sp).map (coord ctx.fr)))) []) []

/-- a tie way that is removed whole (it runs on into the replaced stretch) has its kept part
redrawn: from the track's end point along the way away from the alignment -/
def keptFeatures (ctx : Ctx) (as : Alignments) (t : Traced) (removed : List Nat) : List Feature := Id.run do
  let toXY := ctx.fr.toXY; let osm := ctx.osm
  let mut kept : List (String × String × Line) := []   -- (alignment, label, line)
  for (name, a) in as do
    for (atStart, ties) in [(true, a.ties.start), (false, a.ties.«end»)] do
    for (n, tie) in ties do
      if !removed.contains tie.way then continue
      -- tracks are numbered across alignments (a branch's run beside its parent's), so look everywhere
      let line := (t.tracks.foldl (fun acc (_, ls) => acc ++ ls) []).find? (·.1 == n) |>.map (·.2) |>.getD #[]
      if line.size < 2 then continue
      let p0 := if atStart then line[0]! else line.back!            -- the track's end on the tie
      let p1 := if atStart then line[1]! else line[line.size - 2]!
      let wpts := (osm.wayNodes tie.way).map toXY
      let ux := p0.x - p1.x; let uy := p0.y - p1.y                   -- direction away from the alignment
      let ahead := (List.range wpts.size).filter fun j => (wpts[j]!.x - p0.x) * ux + (wpts[j]!.y - p0.y) * uy > halfM
      match ahead with
      | [] => continue
      | a0 :: _ =>
        let seq := if a0 > 0 && a0.toFloat >= wpts.size.toFloat / 2.0 then wpts.extract a0 wpts.size
                   else (wpts.extract 0 ((ahead.foldl max 0) + 1)).reverse
        kept := kept ++ [(name, s!"{name} track {n}: the existing track beyond the tie", #[p0] ++ seq)]
  return kept.zipIdx.map fun ((name, label, line), k) =>
    feature "railway_line_high" ((kindOf ctx as name).track ++ [("state", .str "present"),
             ("highspeed", .bool false), ("crayon", .str "kept"), ("track", .str s!"kept-{k + 1}"), ("name", .str label)])
      (lineString (line.toList.map (coord ctx.fr)))

/-- loose fix-up pieces in the existing throat -/
def extraFeatures (ctx : Ctx) (as : Alignments) : IO (List Feature) := do
  let toXY := ctx.fr.toXY; let osm := ctx.osm
  let mut out : List Feature := []
  for (ex, k) in ctx.c.extras.zipIdx do
    match ex with
    | .join name fromWay fromNode reverse after atNode toWay toNode =>
      let wpts := osm.wayNodes fromWay; let i0 := osm.nodeIndex fromWay fromNode
      -- the existing track from the leaving point on, walked in 2 m steps so the tail can start
      -- as late as it likes; with `reverse` the line starts at the node itself, heading against
      -- the way's direction, and only the next node is used for the bearing
      let run : Line := (if reverse then #[wpts[i0 + 1]!, wpts[i0]!] else wpts.extract i0 wpts.size).map toXY
      if run.size < 2 then throw (IO.userError s!"join from way {fromWay}: need a neighbour node to take a bearing from")
      let mut base := densify run
      match after with
      | some aft =>   -- the curve begins `after` metres of straight past the node
        let ⟨ax, ay⟩ := base[base.size - 2]!; let ⟨bx, bY⟩ := base.back!; let d := dist ⟨ax, ay⟩ ⟨bx, bY⟩
        for kk in [1:truncNat (aft / STEP) + 1] do
          base := base.push ⟨bx + (bx - ax) / d * kk.toFloat * STEP, bY + (bY - ay) / d * kk.toFloat * STEP⟩
      | none => pure ()
      let line ← tail ctx as base toNode toWay 40.0 (if atNode || after.isSome then some 1 else none)
      out := out ++ [feature "railway_line_high" (proposedTrack ctx.c.kind ctx.c.level ++ [("track", .str s!"extra-{k + 1}"), ("name", .str name)]) (lineString (line.toList.map (coord ctx.fr)))]
    | .along name ways between =>
      let mut chain := chainWays ctx ways
      match between with
      | some (p, q) =>
        let i := argmin chain fun c => dist (toXY c) (toXY p)
        let j := argmin chain fun c => dist (toXY c) (toXY q)
        chain := if i <= j then chain.extract i (j + 1) else (chain.extract j (i + 1)).reverse
      | none => pure ()
      out := out ++ [feature "railway_line_high" (proposedTrack ctx.c.kind ctx.c.level ++ [("track", .str s!"extra-{k + 1}"), ("name", .str name)]) (lineString (chain.toList.map coordLL))]
    | .nonRevenue name ways service =>
      -- each way on its own geometry; the style colours service tracks (black, thin) only for
      -- `feature` rail with no `usage`, so that is what they are drawn as, whatever their kind
      for w in ways do
        out := out ++ [feature "railway_line_high" [("feature", .str "rail"), ("service", .str service),
          ("state", .str "present"), ("highspeed", .bool false), ("crayon", .str "non-revenue"),
          ("track", .str s!"extra-{k + 1}-{w}"), ("name", .str name), ("way_length", J.float (lineLength ((osm.wayNodes w).map toXY)) 1)]
          (lineString ((osm.wayNodes w).toList.map coordLL))]
    | .converted name ways =>
      for w in ways do
        let service := match (osm.way w).tag "service" with
          | some s => [("service", J.str s)]
          | none => []
        out := out ++ [feature "railway_line_high" (ctx.c.kind.track ++ service ++ [("state", .str "present"),
          ("highspeed", .bool false), ("crayon", .str "converted"), ("track", .str s!"extra-{k + 1}-{w}"),
          ("name", .str name), ("way_length", J.float (lineLength ((osm.wayNodes w).map toXY)) 1)])
          (lineString ((osm.wayNodes w).toList.map coordLL))]
  return out

/-- a platform beside an existing way: `length` metres of it about the node nearest `centre`,
offset to its `side` -/
def transferPlatform (ctx : Ctx) (station : Station) (tp : TransferPlatform) : Feature :=
  let toXY := ctx.fr.toXY; let coord := coord ctx.fr
  let g := densify ((chainWays ctx tp.ways).map toXY)
  let c := toXY tp.centre
  let k := argmin g (dist · c)
  let half := truncNat (tp.length / f2 / STEP)
  let seg := g.extract (k - half) (k + half + 1)
  let pts : Array Pt := seg.zipIdx.map fun (q, j) => ⟨q.x, q.y, bearingAt seg j, f0⟩
  let sideSign := if tp.side == .left then f1 else -f1
  let e1 := sideSign * station.edgeGap; let e2 := sideSign * (station.edgeGap + tp.width)
  let ring := (offset pts e2).toList.map coord ++ (offset pts e1).reverse.toList.map coord
  feature "standard_railway_platforms" [("feature", .str "platform"), ("state", .str "present"),
           ("crayon", .str "platform"), ("ref", .str tp.ref), ("name", .str s!"Platform {tp.ref}")]
    (polygon (ring ++ [ring.head!]))

/-- the convex hull of points, counter-clockwise (Andrew's monotone chain) -/
def convexHull (ps : List XY) : List XY := Id.run do
  let pts := ps.toArray.qsort fun a b => a.x < b.x || (a.x == b.x && a.y < b.y)
  if pts.size < 3 then return pts.toList
  let cross (o a b : XY) : Float := (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)
  let mut lower : Array XY := #[]
  for p in pts do
    while lower.size >= 2 && cross lower[lower.size - 2]! lower[lower.size - 1]! p <= 0.0 do
      lower := lower.pop
    lower := lower.push p
  let mut upper : Array XY := #[]
  for p in pts.reverse do
    while upper.size >= 2 && cross upper[upper.size - 2]! upper[upper.size - 1]! p <= 0.0 do
      upper := upper.pop
    upper := upper.push p
  return (lower.pop ++ upper.pop).toList

/-- a circle of `r` metres around `c`, as arc points every `step` degrees -/
def circle (c : XY) (r : Float) (step : Float := 10.0) : List XY :=
  (List.range (truncNat (deg360 / step))).map fun k =>
    let a := radians (k.toFloat * step); ⟨c.x + r * Float.cos a, c.y + r * Float.sin a⟩

/-- a convex polygon (counter-clockwise) grown by `r` metres with round corners, as PostGIS's
`ST_Buffer` grows the convex hulls the map's station areas are made of: each corner becomes an
arc, every `step` degrees, from the outward normal of the edge before it to that of the edge
after it -/
def bufferConvex (hull : List XY) (r : Float) (step : Float := 10.0) : List XY := Id.run do
  let h := hull.toArray
  if h.size < 3 then return circle (h.getD 0 ⟨0.0, 0.0⟩) r step
  let normal (a b : XY) : Float := Float.atan2 (-(b.x - a.x)) (b.y - a.y)
  let mut out : List XY := []
  for i in [0:h.size] do
    let v := h[i]!
    let a0 := normal h[(i + h.size - 1) % h.size]! v
    let a1' := normal v h[(i + 1) % h.size]!
    let a1 := if a1' < a0 then a1' + f2 * pi else a1'
    let n := ceilNat ((a1 - a0) / radians step)
    for k in [0:n + 1] do
      let a := a0 + (a1 - a0) * k.toFloat / (if n == 0 then f1 else n.toFloat)
      out := out ++ [⟨v.x + r * Float.cos a, v.y + r * Float.sin a⟩]
  return out

/-- how far a point is from the segment a–b -/
def segmentDistance (p a b : XY) : Float :=
  let dx := b.x - a.x; let dy := b.y - a.y; let L2 := dx * dx + dy * dy
  let t := if L2 <= 1e-12 then f0 else max f0 (min f1 (((p.x - a.x) * dx + (p.y - a.y) * dy) / L2))
  hypot (a.x + t * dx - p.x) (a.y + t * dy - p.y)

/-- the existing platforms (their outlines or lines), from `osm_platforms.json` if the crayon
has one -/
def existingPlatforms (ctx : Ctx) : IO (Array (Array LonLat)) := do
  let path := ctx.c.path "osm_platforms.json"
  unless ← path.pathExists do return #[]
  let osm ← loadOsm path
  return osm.order.map fun id => (osm.way id).geometry

/-- the platforms, and the station area (the map's blob: as the map draws a station, 50 m around
the convex hull of its platforms), and the stop area outline around it and the stations it is an
interchange with (20 m around the convex hull of their areas, as the map draws a stop area group,
taking the others' areas as 50 m around their positions) -/
def stationFeatures (ctx : Ctx) (as : Alignments) (shifts : Shifts) (t : Traced) (station : Station) : IO (List Feature) := do
  let toXY := ctx.fr.toXY; let coord := coord ctx.fr
  let ppts := ((t.traced.find? (·.1 == station.on)).map (·.2)).getD #[]
  let main := as.get ctx.c.main
  let shifts := ((shifts.find? (·.1 == station.name)).map (·.2)).getD []
  let ⟨s, i⟩ := chainageOf ppts (toXY station.near)
  let half := truncNat (station.length / f2 / STEP)
  let seg := ppts.extract (i - half) (i + half + 1)
  let stationOffset (n : Nat) : Float := trackOffsetBase ctx as n main + stationShift shifts n
  let mut edges : List Float := []
  let mut platformPoints : List XY := []
  let mut out : List Feature := []
  for pf in station.platforms do
    let gap := station.edgeGap
    let (lo, hi) := match pf.between, pf.outside with
      | some (a, b), _ =>
        let oa := stationOffset a; let ob := stationOffset b
        (min oa ob + gap, max oa ob - gap)
      | none, some o' =>
        let o := stationOffset o'
        -- the side away from the other tracks (the main's, and a branch's beside them)
        let total := main.tracks + (((as.branchOf ctx.c.main).map (·.2.tracks)).getD 0)
        let others := ((List.range total).map (· + 1)).filter (· != o') |>.map stationOffset
        let outward := if o >= fmax others 0.0 then 1.0 else -1.0
        let e1 := o + outward * gap; let e2 := o + outward * (gap + pf.width)
        (min e1 e2, max e1 e2)
      | none, none => (0.0, 0.0)
    edges := edges ++ [lo, hi]
    platformPoints := platformPoints ++ (offset seg hi).toList ++ (offset seg lo).toList
    let ring := (offset seg hi).toList.map coord ++ (offset seg lo).reverse.toList.map coord
    out := out ++ [feature "standard_railway_platforms" [("feature", .str "platform"), ("state", .str "present"),
                            ("crayon", .str "platform"), ("ref", .str pf.ref), ("name", .str s!"Platform {pf.ref}")]
                           (polygon (ring ++ [ring.head!]))]
  out := out ++ station.transfer.map (transferPlatform ctx station)
  -- a station without platforms is the band its tracks span
  let members := if platformPoints.isEmpty then
      (offset seg (fmin edges 0.0)).toList ++ (offset seg (fmax edges 0.0)).toList
    else platformPoints
  let area := bufferConvex (convexHull members) 50.0
  let ring := area.map coord
  let props : List (String × J) := [("feature", .str "station"), ("station", .str (kindOf ctx as station.on).station), ("state", .str "present"), ("name", .str station.name),
                                    ("label", .str station.name), ("localized_name", .str station.name), ("station_size", .str "normal"), ("crayon", .str "station")]
  out := out ++ [feature "standard_railway_grouped_stations" props (polygon (ring ++ [ring.head!])),
                 feature "standard_railway_text_stations" props
                   (J.obj [("type", .str "Point"), ("coordinates", coord ppts[i]!.xy)])]
  -- the existing platforms near enough to be a transfer (their stations' areas are the map's
  -- blob around their platforms, so their points stand in for them as `groupedWith`'s do)
  let platforms ← existingPlatforms ctx
  let near := toXY station.near
  let transfers := if ctx.c.transferRadius <= 0.0 then [] else
    platforms.toList.filter fun pl => (List.range (pl.size - 1)).any fun k =>
      segmentDistance near (toXY pl[k]!) (toXY pl[k + 1]!) <= ctx.c.transferRadius
  let points := station.groupedWith ++ transfers.flatMap (·.toList)
  unless points.isEmpty do
    let others := points.flatMap fun p => circle (toXY p) 50.0
    let group := (bufferConvex (convexHull (area ++ others)) 20.0).map coord
    out := out ++ [feature "standard_railway_grouped_station_areas"
                           [("feature", .str "station_area_group"), ("crayon", .str "station")]
                           (polygon (group ++ [group.head!]))]
  IO.println s!"{station.name}: at chainage {fixed s 0} m of {station.on}; track shifts through it: {shifts.map fun (n, d) => s!"{n}: {shortest d 2}"}; {station.platforms.length} platforms, {station.transfer.length} transfer platforms"
  return out

def osmTags (tags : List (String × String)) : J := .obj (tags.map fun (k, v) => (k, .str v))

/-- an existing feature the overlay removes, by its id in the layer's tiles: a snapshot of it as
the overlay was made against, so that a change to it since shows the overlay needs redoing. The
map goes by the id alone. Its OSM tags and geometry are given where the id names an element of
the OSM extract, the way of a track (`railway_line_high`) or a platform (`way-…`) or the node of
a stop position; else (a station, a stop area, an element not in the extract) they are null. -/
def removedFeature (osm : OsmData) (layer : String) (id : TileId) : Feature :=
  let ofWay (w : Nat) := (osm.ways[w]?).map fun w =>
    (osmTags w.tags, lineString (w.geometry.toList.map coordLL))
  let ofNode (n : Nat) := (osm.nodes[n]?).map fun n =>
    (osmTags n.tags, J.obj [("type", .str "Point"), ("coordinates", coordLL n.pos)])
  let (idJ, snapshot) := match id with
    | .num n => (J.nat n,
        if layer == "railway_line_high" then ofWay n
        else if layer == "standard_railway_stop_positions" then ofNode n
        else none)
    | .str s => (J.str s,
        if s.startsWith "way-" then (s.drop 4).toNat?.bind ofWay else none)
  let (props, geometry) := snapshot.getD (.null, .null)
  (layer, J.obj [("type", .str "Feature"), ("id", idJ), ("properties", props), ("geometry", geometry)])

def run (c : Crayon) : IO Unit := do
  let ctx ← Ctx.load c
  let as ← loadAlignments c.alignments (c.path "fit.json")
  let shifts := allShifts ctx as
  let t ← traceAll ctx as shifts
  let t ← applyTails ctx as t
  let mut stations : List Feature := []
  for st in c.stations do stations := stations ++ (← stationFeatures ctx as shifts t st)
  -- the existing tracks the proposal replaces, removed by the overlay: OpenRailwayMap lists
  -- tracks by OSM way id in the `railway_line_high` tile layer; then the crayon's other removed
  -- features, by tile layer
  let replaced := c.replaced ctx.osm ctx.fr as
  let nodes ← existingNodes ctx
  let features := trackFeatures ctx as t ++ switchFeatures ctx as t replaced nodes ++ bufferFeatures ctx as t ++ keptFeatures ctx as t replaced ++ (← extraFeatures ctx as) ++ stations
  let removed : List Feature := replaced.map (removedFeature ctx.osm "railway_line_high" <| .num ·) ++
    (c.removesAlso ++ (endedBufferStops ctx as t replaced nodes).map (fun ((l, id) : String × TileId) => (l, [id]))).flatMap
      fun ((layer, ids) : String × List TileId) => ids.map (removedFeature ctx.osm layer)
  -- the overlay format: per tile layer, a collection of the features drawn as that layer
  -- (`added`) and one of the layer's existing features it removes (`removed`), each left out
  -- when empty
  let layers := (features.map (·.1) ++ removed.map (·.1)).eraseDups
  let collection (fs : List J) : J := J.obj [("type", .str "FeatureCollection"), ("features", .arr fs)]
  let overlay := J.obj <| layers.map fun layer =>
    let ofLayer (fs : List Feature) := fs.filterMap fun (l, f) => if l == layer then some f else none
    let part (key : String) (fs : List J) := if fs.isEmpty then [] else [(key, collection fs)]
    (layer, J.obj (part "added" (ofLayer features) ++ part "removed" (ofLayer removed)))
  IO.FS.writeFile (c.path c.output) (overlay.renderPretty ++ "\n")
  let others := (c.removesAlso.map (·.2.length)).foldl (· + ·) 0
  IO.println s!"{features.length} features written, {replaced.length} existing ways and {others} other features removed"

end Crayon.Export
