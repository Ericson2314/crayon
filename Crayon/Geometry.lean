import Crayon.Basic
/-! Horizontal alignment geometry: tangents and spiral-arc-spiral curves (Euler spirals, so
curvature ramps linearly) integrated by curvature into a polyline of local metres. -/
namespace Crayon

/-- a resolved alignment element; a radius is signed, positive turning left -/
inductive Element
  | tangent (length : Float)
  | curve (radius spiral arc : Float)
deriving Repr, Inhabited

/-- a curve's numbers -/
structure Curve where
  radius : Float
  spiral : Float
  arc : Float
deriving Repr, Inhabited

def Element.curve? : Element → Option Curve
  | .curve r ls arc => some ⟨r, ls, arc⟩
  | .tangent _ => none

/-- a traced point: position, bearing (degrees clockwise from north), curvature -/
structure Pt where
  x : Float
  y : Float
  bearing : Float
  kappa : Float
deriving Repr, Inhabited

def Pt.xy (p : Pt) : XY := ⟨p.x, p.y⟩

def STEP : Float := 2.0   -- metres between traced points

/-- a piece of constant or linearly changing curvature; kappa = 1/R, left positive -/
structure Piece where
  length : Float
  k0 : Float
  k1 : Float

def curvatureProfile (elements : List Element) : List Piece :=
  elements.foldr (fun el acc =>
    match el with
    | .tangent l => ⟨l, f0, f0⟩ :: acc
    | .curve r ls arc =>
      let k := f1 / r
      (if ls != f0 then [⟨ls, f0, k⟩] else []) ++
      (if arc > f0 then [⟨arc, k, k⟩] else []) ++
      (if ls != f0 then [⟨ls, k, f0⟩] else []) ++ acc) []

/-- the polyline: a point every STEP metres, plus the end of every piece -/
def trace (start : XY) (bearingDeg : Float) (elements : List Element) : Array Pt := Id.run do
  let mut x := start.x; let mut y := start.y
  let mut theta := radians (deg90 - bearingDeg)     -- math angle: east = 0, counter-clockwise
  let mut out : Array Pt := #[⟨x, y, bearingDeg, f0⟩]
  for ⟨length, k0, k1⟩ in curvatureProfile elements do
    if length <= f0 then continue   -- a zero-length piece (a straight the fit has shrunk away) adds nothing
    let n := max 1 (ceilNat (length / STEP))
    let h := length / n.toFloat
    for i in [0:n] do
      let s0 := i.toFloat * h; let s1 := (i + 1).toFloat * h
      let ka := k0 + (k1 - k0) * (s0 / length)
      let kb := k0 + (k1 - k0) * (s1 / length)
      let km := (ka + kb) / f2
      let thetaMid := theta + km * h / f2
      x := x + h * Float.cos thetaMid; y := y + h * Float.sin thetaMid
      theta := theta + km * h
      out := out.push ⟨x, y, fmod (deg90 - degrees theta) deg360, kb⟩
  return out

/-- the point at signed distance `d` (left positive) from a traced point -/
def Pt.offsetBy (p : Pt) (d : Float) : XY :=
  let theta := radians (deg90 - p.bearing)
  ⟨p.x - d * Float.sin theta, p.y + d * Float.cos theta⟩

/-- polyline parallel to the traced centreline at signed distance d -/
def offset (points : Array Pt) (d : Float) : Array XY := points.map (·.offsetBy d)

/-- a place along a traced polyline: chainage (metres) and the index of the traced point -/
structure Chainage where
  s : Float
  index : Nat

/-- the traced point nearest to xy -/
def chainageOf (points : Array Pt) (xy : XY) : Chainage :=
  let i := argmin points (fun p => dist p.xy xy)
  ⟨i.toFloat * STEP, i⟩

def minRadius (elements : List Element) : Float :=
  elements.foldl (fun m el => match el with | .curve r _ _ => min m (Float.abs r) | _ => m) (1.0 / 0.0)


/-- a position and a direction of travel -/
structure Pose where
  x : Float
  y : Float
  bearing : Float
deriving Repr, Inhabited

def Pose.xy (p : Pose) : XY := ⟨p.x, p.y⟩

/-- the pose at exact chainage s, interpolated between traced points -/
def pointAt (points : Array Pt) (s : Float) : Pose :=
  let sMax := (points.size - 1).toFloat * STEP
  let s := max f0 (min s sMax)
  let i := min (truncNat (s / STEP)) (points.size - 2)
  let f := s / STEP - i.toFloat
  let p0 := points[i]!; let p1 := points[i + 1]!
  let db := turnBetween p1.bearing p0.bearing
  ⟨p0.x + f * (p1.x - p0.x), p0.y + f * (p1.y - p0.y), fmod (p0.bearing + f * db) deg360⟩

/-- signed offset of point q left of the line through (x, y) with bearing brg -/
def lateral (x y brg : Float) (q : XY) : Float :=
  let theta := radians (deg90 - brg)
  let ux := Float.cos theta
  let uy := Float.sin theta
  (q.y - y) * ux - (q.x - x) * uy

/-- distance of point q ahead of (x, y) along bearing brg -/
def along (x y brg : Float) (q : XY) : Float :=
  let theta := radians (deg90 - brg)
  (q.x - x) * Float.cos theta + (q.y - y) * Float.sin theta

end Crayon
