/-! Small numeric helpers shared by the pipeline, matching the Python they replace. -/
namespace Crayon

/-- (longitude, latitude), degrees. A structure rather than a pair: Lean keeps a structure's
Float fields unboxed, a pair's not, and these are everywhere in the hot loops. -/
structure LonLat where
  lon : Float
  lat : Float
deriving Repr, Inhabited

/-- local metres (east, north) -/
structure XY where
  x : Float
  y : Float
deriving Repr, Inhabited

/-! Float literals inside a lambda or loop body are rebuilt on every evaluation (through
`Float.ofScientific`, big-integer arithmetic), which made the first version of this code
slower than CPython. Top-level constants are built once, so hot code uses these. -/
def pi : Float := 3.141592653589793
def f0 : Float := 0.0
def f1 : Float := 1.0
def f2 : Float := 2.0
def half : Float := 0.5
def deg90 : Float := 90.0
def deg180 : Float := 180.0
def deg360 : Float := 360.0
def radians (deg : Float) : Float := deg * (pi / 180.0)
def degrees (rad : Float) : Float := rad * (180.0 / pi)

/-- Python's `x % m` for floats: the result has the sign of `m`. -/
def fmod (x m : Float) : Float := x - m * Float.floor (x / m)

/-- `(a - b + 180) % 360 - 180`: the signed turn from bearing `b` to bearing `a`. -/
def turnBetween (a b : Float) : Float := fmod (a - b + deg180) deg360 - deg180

/-- degrees apart, as a plain Euclidean number: only for picking the nearest node -/
def LonLat.dist (p q : LonLat) : Float := Float.sqrt ((p.lon - q.lon) * (p.lon - q.lon) + (p.lat - q.lat) * (p.lat - q.lat))
instance : ToString LonLat := ⟨fun p => s!"({p.lon}, {p.lat})"⟩

def dist (p q : XY) : Float := Float.sqrt ((p.x - q.x) * (p.x - q.x) + (p.y - q.y) * (p.y - q.y))
def hypot (x y : Float) : Float := Float.sqrt (x * x + y * y)

/-- bearing (degrees clockwise from north) of the segment from `a` to `b` -/
def segmentBearingXY (a b : XY) : Float := fmod (degrees (Float.atan2 (b.x - a.x) (b.y - a.y))) deg360

/-- Python's `int(x)` for non-negative `x` -/
def truncNat (x : Float) : Nat := if x <= 0.0 then 0 else (Float.floor x).toUInt64.toNat
def ceilNat (x : Float) : Nat := if x <= 0.0 then 0 else (Float.ceil x).toUInt64.toNat

/-- Python's `round(x, n)` (to nearest, halves away from zero, which is what it comes to here) -/
def roundTo (x : Float) (decimals : Nat) : Float :=
  let scale := (10.0 : Float) ^ decimals.toFloat
  Float.round (x * scale) / scale

/-- `x` printed with exactly `decimals` decimals, like C's `%.nf` -/
def fixed (x : Float) (decimals : Nat) : String :=
  let scale := (10.0 : Float) ^ decimals.toFloat
  let neg := x < 0.0
  let n := (Float.round (Float.abs x * scale)).toUInt64.toNat
  let s := toString n
  let s := if s.length <= decimals then String.ofList (List.replicate (decimals + 1 - s.length) '0') ++ s else s
  let (ip, fp) := (s.take (s.length - decimals), s.drop (s.length - decimals))
  (if neg && n != 0 then "-" else "") ++ ip ++ (if decimals == 0 then "" else "." ++ fp)

/-- shortest form: `fixed` with trailing zeros (and a bare point) removed, as Python prints floats -/
def shortest (x : Float) (decimals : Nat) : String :=
  let s := fixed x decimals
  if s.contains '.' then
    let cs := s.toList.reverse.dropWhile (· == '0')
    let cs := cs.dropWhile (· == '.')
    String.ofList cs.reverse
  else s

/-- index of the element minimising `f` (specialised per call site, so the loop is a plain loop) -/
@[specialize] def argmin {α : Type} (xs : Array α) (f : α → Float) : Nat :=
  let rec go (i best : Nat) (bestV : Float) : Nat :=
    if h : i < xs.size then
      let v := f xs[i]
      if v < bestV then go (i + 1) i v else go (i + 1) best bestV
    else best
  termination_by xs.size - i
  if h : 0 < xs.size then go 1 0 (f xs[0]) else 0

def fmin (xs : List Float) (dflt : Float) : Float := xs.foldl min (xs.headD dflt)
def fmax (xs : List Float) (dflt : Float) : Float := xs.foldl max (xs.headD dflt)

/-! Small fixed-length vectors for the solvers: unknowns, residuals, Jacobians. -/
abbrev Vec2 := Vector Float 2
abbrev Vec3 := Vector Float 3
abbrev Mat2 := Vector Vec2 2   -- rows

def Vec2.dot (u v : Vec2) : Float := u[0] * v[0] + u[1] * v[1]
def Vec2.axpy (a : Float) (x y : Vec2) : Vec2 := #v[a * x[0] + y[0], a * x[1] + y[1]]

def Mat2.det (J : Mat2) : Float := J[0][0] * J[1][1] - J[0][1] * J[1][0]
/-- the x with J x = -r (Cramer's rule) -/
def Mat2.solveNeg (J : Mat2) (r : Vec2) : Vec2 :=
  let det := J.det
  #v[(-r[0] * J[1][1] + r[1] * J[0][1]) / det, (-J[0][0] * r[1] + J[1][0] * r[0]) / det]

/-- bisection for a root of `f` on [lo, hi] (60 halvings), `none` if the ends agree in sign -/
def bisect (f : Float → Float) (lo hi : Float) (iters : Nat := 60) : Option Float := Id.run do
  let mut lo := lo; let mut hi := hi
  let mut flo := f lo; let fhi := f hi
  if flo * fhi > f0 then return none
  for _ in [0:iters] do
    let mid := (lo + hi) / f2; let fm := f mid
    if flo * fm <= f0 then hi := mid
    else lo := mid; flo := fm
  return some ((lo + hi) / f2)

end Crayon
