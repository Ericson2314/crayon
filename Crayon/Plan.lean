import Lean.Data.Json
import Crayon.Frame
import Crayon.Osm
import Crayon.Way
/-! `crayon plan <spec.json>`: lay out an alignment along a guide line (such as a proposal's
drawn line), tangents and spiral–arc–spiral curves through the guide's corners from a start
tie, and print them as the `elements` of a design module. A crayon's design is still its Lean
module; this only fills in numbers, which the module then states.

The spec (JSON):
- `osm`: the crayon's osm_rail.json
- `guide`: the guide, `[[lon, lat], ...]` in the direction of travel; a file of them (as
  `crayon abb guide` writes); or `{"geojson": path, "name": feature name, "reverse": bool}`
- `start`: `{"way": id, "node": [lon, lat], "track": n}`, the reference start tie (its
  direction as the fit takes it, set off towards the guide, or `heading`); or
  `{"point": [lon, lat], "bearing": deg}`, a free start
- `heading`: roughly which way the start sets off, when the guide's second point does not say
- `tracks`: tracks in the band (default 2); `spacing`: metres between them
- `end`: `"terminal"` (default: to the guide's end and `overrun` metres on) or `"fit"` (the
  last straight, curve and tangent left to the fit onto an end tie)
- `overrun`: metres of straight past the guide's end at a terminal (default 60)
- `tolerance`: metres the simplified guide may stray from the drawn one (default 12)
- `radii`: the radii to try, largest first (default 3000 down to `minRadius`)
- `minRadius`: the tightest curve allowed (default 150, a subway's)
- `cornerRadii`: `{"k": R or [R, ...]}`, the radius (or the radii to try) at corner k, as
  numbered in the output, in place of `radii` (e.g. to keep a platform off a curve)
- `spiral`: spiral length for curves of 600 m or more (default 60); `spiralShort`: for tighter
  curves (default 40; a tram's are shorter)
- `startStraight`: metres of straight kept after the start, where the test measures the
  slope at the tie (default 20)
- `stations`: `[[name, [lon, lat]], ...]`, reported: how far each is off the line, and how
  much straight it has either side

It prints the elements, the corners with their turns and radii, how far the laid-out line
strays from the guide, and the stations. The frame is the tool's, metres around the start. -/
namespace Crayon.Plan
open Lean

-- --- the spec ---

def num? (j : Json) : Option Float := (getFloat j).toOption
def field? (j : Json) (k : String) : Option Json := (j.getObjVal? k).toOption
def floatOr (j : Json) (k : String) (d : Float) : Float := ((field? j k).bind num?).getD d
def lonLat? (j : Json) : Option LonLat := do
  let a ← j.getArr?.toOption
  return ⟨← num? (← a[0]?), ← num? (← a[1]?)⟩
def lonLats (j : Json) : Array LonLat := ((j.getArr?.toOption).getD #[]).filterMap lonLat?

/-- the guide, in its three forms -/
def loadGuide (g : Json) : IO (Array LonLat) := do
  match g with
  | .arr _ => return lonLats g
  | .str path => return lonLats (← IO.ofExcept (Json.parse (← IO.FS.readFile path)))
  | _ =>
    let path ← IO.ofExcept (g.getObjValAs? String "geojson")
    let name ← IO.ofExcept (g.getObjValAs? String "name")
    let reverse := (g.getObjValAs? Bool "reverse").toOption.getD false
    let fc ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
    for f in (← IO.ofExcept (fc.getObjVal? "features" >>= Json.getArr?)) do
      let n := ((f.getObjVal? "properties" >>= (·.getObjValAs? String "Name")).toOption.getD "").trim
      if n == name then
        let geom ← IO.ofExcept (f.getObjVal? "geometry")
        let cs ← IO.ofExcept (geom.getObjVal? "coordinates" >>= Json.getArr?)
        let pts := if (geom.getObjValAs? String "type").toOption == some "LineString" then lonLats (.arr cs)
          else cs.foldl (fun acc part => acc ++ lonLats part) #[]
        return if reverse then pts.reverse else pts
    throw (IO.userError s!"no guide {name} in {path}")

-- --- plane geometry ---

def unitOf (brg : Float) : XY := ⟨Float.sin (radians brg), Float.cos (radians brg)⟩
def bearingOf (u : XY) : Float := fmod (degrees (Float.atan2 u.x u.y)) deg360

/-- Ramer–Douglas–Peucker: the guide's corners, within `tol` metres of it -/
partial def rdp (pts : Array XY) (tol : Float) : Array XY :=
  if pts.size < 3 then pts else
  let a := pts[0]!; let b := pts.back!
  let dx := b.x - a.x; let dy := b.y - a.y; let L := max (hypot dx dy) 1e-9
  let (i, dmax) := (List.range (pts.size - 2)).foldl (fun (bi, bd) k =>
    let p := pts[k + 1]!
    let d := Float.abs ((p.x - a.x) * dy - (p.y - a.y) * dx) / L
    if d > bd then (k + 1, d) else (bi, bd)) (1, -1.0)
  if dmax <= tol then #[a, b]
  else (rdp (pts.extract 0 (i + 1)) tol).pop ++ rdp (pts.extract i pts.size) tol

/-- where the line through p along u meets the line through q along v, and how far along u -/
def intersect (p u q v : XY) : Option (XY × Float) :=
  let den := u.x * v.y - u.y * v.x
  if Float.abs den < 1e-9 then none else
  let t := ((q.x - p.x) * v.y - (q.y - p.y) * v.x) / den
  some (⟨p.x + t * u.x, p.y + t * u.y⟩, t)

/-- from a corner to where a spiral–arc–spiral curve through it starts: radius R, spirals Ls,
turn D degrees -/
def tangentDistance (R Ls D : Float) : Float :=
  let p := Ls * Ls / (24.0 * R); let k := Ls / f2 - Ls * Ls * Ls / (240.0 * R * R)
  (R + p) * Float.tan (radians (Float.abs D) / f2) + k

/-- how far a point is from the segment a–b -/
def segDist (p a b : XY) : Float :=
  let L := dist a b
  let s := (p.x - a.x) * (b.x - a.x) + (p.y - a.y) * (b.y - a.y)
  if 0.0 <= s && s <= L * L then Float.abs ((p.x - a.x) * (b.y - a.y) - (p.y - a.y) * (b.x - a.x)) / max 1e-9 L
  else min (dist p a) (dist p b)

def defaultRadii : List Float :=
  [3000, 2500, 2000, 1500, 1200, 1000, 900, 800, 700, 600, 500, 450, 400, 350, 300, 250, 220,
   200, 180, 160, 150, 130, 120, 110, 100]

structure Corner where
  pi : XY
  turn : Float   -- degrees, positive right
deriving Inhabited

structure Chosen where
  R : Float
  Ls : Float
  T : Float      -- tangent distance
deriving Inhabited

def run (specPath : String) : IO Unit := do
  let spec ← IO.ofExcept (Json.parse (← IO.FS.readFile specPath))
  let osm ← loadOsm (← IO.ofExcept (spec.getObjValAs? String "osm"))
  let guide ← loadGuide (← IO.ofExcept (spec.getObjVal? "guide"))
  if guide.size < 2 then throw (IO.userError "the guide needs two points or more")
  let tracks := ((spec.getObjValAs? Nat "tracks").toOption).getD 2
  let spacing ← IO.ofExcept (spec.getObjVal? "spacing" >>= getFloat)
  let st ← IO.ofExcept (spec.getObjVal? "start")
  let terminal := (spec.getObjValAs? String "end").toOption.getD "terminal" != "fit"
  -- the start: the reference track on the tie node, along the way as the fit will take it
  let (fr, c0, brg) ← match (st.getObjValAs? Nat "way").toOption with
    | some way =>
      let node ← IO.ofExcept ((lonLat? (← IO.ofExcept (st.getObjVal? "node"))).elim (.error "start: no node") .ok)
      let fr := Frame.ofOrigin node
      let rough := (field? spec "heading" >>= num?).getD (segmentBearingXY (fr.toXY node) (fr.toXY guide[min (guide.size - 1) 1]!))
      let brg := osm.wayDirection fr way node rough true
      let track := (st.getObjValAs? Nat "track").toOption.getD 1
      let d := (offsets spacing tracks)[track - 1]!   -- the track is the centreline offset by d to the left
      let u := unitOf brg; let n := fr.toXY node
      pure (fr, (⟨n.x + d * u.y, n.y - d * u.x⟩ : XY), brg)
    | none =>
      let p ← IO.ofExcept ((lonLat? (← IO.ofExcept (st.getObjVal? "point"))).elim (.error "start: no way or point") .ok)
      pure (Frame.ofOrigin p, (⟨0.0, 0.0⟩ : XY), ← IO.ofExcept (st.getObjVal? "bearing" >>= getFloat))
  -- the guide from where it passes the start, simplified to its corners
  let G := guide.map fr.toXY
  let j := argmin G (dist · c0)
  let G := (G.extract j G.size).filter (dist · c0 > 1.0)
  let simp := rdp G (floatOr spec "tolerance" 12.0)
  -- the lines: the start ray, then the simplified guide's segments; the corners are where
  -- consecutive lines meet (near-straight ones dropped, and ones behind)
  let lines : Array (XY × XY) := #[(c0, unitOf brg)] ++ (List.range (simp.size - 1)).toArray.map fun k =>
    (simp[k]!, unitOf (segmentBearingXY simp[k]! simp[k + 1]!))
  let mut corners : Array Corner := #[]
  let mut cur := lines[0]!
  for ln in lines.extract 1 lines.size do
    let D := turnBetween (bearingOf ln.2) (bearingOf cur.2)
    if Float.abs D < 0.3 then continue
    match intersect cur.1 cur.2 ln.1 ln.2 with
    | some (pi, t) => if t >= -1.0 then corners := corners.push ⟨pi, D⟩; cur := ln
    | none => pure ()
  let pts := #[c0] ++ corners.map (·.pi) ++ #[simp.back!]
  let seg := (List.range (pts.size - 1)).toArray.map fun k => dist pts[k]! pts[k + 1]!
  -- the radii: each curve may take what the previous one left of the straight before it, and
  -- half the straight after it (all of it if it is the last)
  let minR := floatOr spec "minRadius" 150.0
  let radii := ((field? spec "radii" >>= fun r => some (lonLatsAsFloats r)).filter (!·.isEmpty)).getD (defaultRadii.filter (· >= minR))
  let spiralLong := floatOr spec "spiral" 60.0
  let spiralShort := floatOr spec "spiralShort" 40.0
  let mut chosen : Array Chosen := #[]
  for k in [0:corners.size] do
    let D := corners[k]!.turn
    let before := seg[k]! - (if h : 0 < chosen.size then chosen[chosen.size - 1].T else floatOr spec "startStraight" 20.0)
    let after := if k == corners.size - 1 then seg[k + 1]! else seg[k + 1]! / f2
    let budget := min before after
    let tries := match field? spec "cornerRadii" >>= (field? · (toString k)) with
      | some (.arr rs) => rs.toList.filterMap num?
      | some r => (num? r).toList
      | none => radii
    let pick (R : Float) : Chosen :=
      -- whole metres, as printed, so the printed curves turn by D exactly; no negative arc
      let Ls := Float.floor (min (if R >= 600.0 then spiralLong else spiralShort) (R * radians (Float.abs D)))
      ⟨R, Ls, tangentDistance R Ls D⟩
    match tries.find? fun R => (pick R).T <= budget with
    | some R => chosen := chosen.push (pick R)
    | none =>
      let c := pick (tries.getLast?.getD (radii.getLast?.getD minR))
      IO.eprintln s!"-- WARNING corner {k}: even R {fixed c.R 0} needs {fixed c.T 0} m of tangent, {fixed budget 0} m available"
      chosen := chosen.push c
  -- the elements
  let overrun := if terminal then floatOr spec "overrun" 60.0 else 0.0
  let mut out : Array String := #[]
  let mut prevT := 0.0
  let nEls := 2 * corners.size + 1
  let fitAt (n : Nat) : Bool := !terminal && n + 3 >= nEls
  for k in [0:corners.size] do
    let c := chosen[k]!; let D := corners[k]!.turn
    let t := seg[k]! - prevT - c.T
    out := out.push s!"    .tangent {if fitAt (2 * k) then ".fit" else fixed t 3},"
    let r := if D < 0.0 then fixed c.R 0 else s!"({fixed (-c.R) 0})"
    let arc := c.R * radians (Float.abs D) - c.Ls
    out := out.push s!"    .curve {r} {fixed c.Ls 0} {if fitAt (2 * k + 1) then ".fit" else fixed arc 3},   -- {if D < 0.0 then "left" else "right"} {fixed (Float.abs D) 1}°"
    prevT := c.T
  out := out.push s!"    .tangent {if fitAt (nEls - 1) then ".fit" else fixed (seg.back! - prevT + overrun) 3}]"
  -- the closing bracket goes before the comment, if the last line has one
  IO.println ("  elements := [\n" ++ "\n".intercalate out.toList)
  let ll (p : XY) : String := let q := fr.toLonLat p; s!"({shortest q.lon 8}, {shortest q.lat 8})"
  IO.println s!"-- start {ll c0} bearing {fixed brg 4}"
  for k in [0:corners.size] do
    let c := chosen[k]!
    IO.println s!"-- corner {k}: {ll corners[k]!.pi} turn {if corners[k]!.turn >= 0.0 then "+" else ""}{fixed corners[k]!.turn 2}° R {fixed c.R 0} spiral {fixed c.Ls 0} tangent {fixed c.T 0} m"
  -- how far the guide's drawn points are from the laid-out straights
  let worst := G.foldl (fun w p => max w ((List.range (pts.size - 1)).foldl (fun b k => min b (segDist p pts[k]! pts[k + 1]!)) 1e18)) 0.0
  IO.println s!"-- the guide strays at most {fixed worst 0} m from the straights; length {fixed (seg.foldl (· + ·) 0.0) 0} m"
  -- the stations: how far each is off the line, and how much straight it has either side (a
  -- 183 m platform needs about 110 m clear of the curves either side of its centre)
  let Ts := #[0.0] ++ chosen.map (·.T)
  for s in ((field? spec "stations").bind (·.getArr?.toOption)).getD #[] do
    let name := ((s.getArrVal? 0 >>= Json.getStr?).toOption).getD "?"
    let some p := (s.getArrVal? 1).toOption.bind lonLat? | continue
    let p := fr.toXY p
    let mut best : Option (Nat × Float × Float) := none
    for k in [0:pts.size - 1] do
      let a := pts[k]!; let b := pts[k + 1]!; let L := dist a b
      let u : XY := ⟨(b.x - a.x) / L, (b.y - a.y) / L⟩
      let along := (p.x - a.x) * u.x + (p.y - a.y) * u.y
      let off := (p.x - a.x) * u.y - (p.y - a.y) * u.x   -- positive: right of the line
      if along < -50.0 || along > L + 50.0 then continue
      let endT := if k + 1 < Ts.size then Ts[k + 1]! else -overrun   -- the straight past a terminal
      let clear := min (along - Ts[k]!) (L - endT - along)
      match best with
      | some (_, o, _) => if Float.abs off < Float.abs o then best := some (k, off, clear)
      | none => best := some (k, off, clear)
    match best with
    | none => IO.println s!"-- station {name}: not along the line"
    | some (k, off, clear) =>
      IO.println s!"-- station {name}: on straight {k}, {if off >= 0.0 then "+" else ""}{fixed off 0} m off (right +), {fixed clear 0} m clear of the curves{if clear >= 110.0 then "" else "  WARNING: platform on a curve"}"
where
  lonLatsAsFloats (j : Json) : List Float := ((j.getArr?.toOption).getD #[]).toList.filterMap num?

end Crayon.Plan
