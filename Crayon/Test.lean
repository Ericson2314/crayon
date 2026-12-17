import Lean.Data.Json
import Crayon.Spec
/-! The smoke test: at every tie, each track ends on its OSM way with the way's slope, and the
reference track (and every tail) ends exactly on the tie node. Reads lirr_reroute.geojson. -/
namespace Crayon.Test
open Crayon Lean

def TOL_M : Float := 0.02        -- metres, for the reference track (coordinates are exported to ~1 mm)
def TOL_M_OTHER : Float := 0.1   -- the other tracks: the OSM ways are not exactly parallel to the reference
def TOL_DEG : Float := 0.01      -- degrees, for the reference track (the tie's node)
def TOL_DEG_OTHER : Float := 0.5 -- the other tracks are parallel offsets; the OSM ways are not exactly parallel
def BASELINE : Nat := 5          -- points (~20 m) over which the final slope is measured

/-- the nearest point of a way to a point: how far, and the bearing of that segment -/
structure WayHit where
  dist : Float
  bearing : Float

def nearestOnWay (ctx : Ctx) (way : Nat) (p : XY) : WayHit := Id.run do
  let pts := (ctx.osm.wayNodes way).map ctx.fr.toXY
  let mut best : WayHit := ⟨1e18, f0⟩
  for i in [0:pts.size - 1] do
    let a := pts[i]!; let b := pts[i + 1]!
    let dx := b.x - a.x; let dy := b.y - a.y
    let t := if dx == f0 && dy == f0 then f0 else max f0 (min f1 (((p.x - a.x) * dx + (p.y - a.y) * dy) / (dx * dx + dy * dy)))
    let d := dist p ⟨a.x + t * dx, a.y + t * dy⟩
    if d < best.dist then best := ⟨d, fmod (degrees (Float.atan2 dx dy)) deg360⟩
  return best

def coordsOf (g : Json) : Array LonLat :=
  match g.getObjVal? "coordinates" with
  | .ok (Json.arr cs) => cs.filterMap fun c => match c with
      | Json.arr #[a, b] => match a.getNum?, b.getNum? with
        | .ok x, .ok y => some ⟨x.toFloat, y.toFloat⟩
        | _, _ => none
      | _ => none
  | _ => #[]

def run (c : Crayon) : IO UInt32 := do
  let ctx ← Ctx.load c
  let osm := ctx.osm; let toXY := ctx.fr.toXY; let segmentBearing := ctx.fr.segmentBearing
  let as ← loadAlignments c.alignments (c.path "fit.json")
  let g ← IO.ofExcept (Json.parse (← IO.FS.readFile (c.path c.output)))
  -- the overlay is per tile layer; the tracks are among `railway_line_high`'s added features
  let features ← IO.ofExcept (g.getObjVal? "railway_line_high" >>= (·.getObjVal? "added") >>= (·.getObjVal? "features") >>= Json.getArr?)
  -- tracks are numbered across a connection and its parent (its tracks run beside the parent's),
  -- and from 1 in an alignment of their own, so index by alignment and number, a tie looking first
  -- among its own alignment's; a track cut at level changes comes as several features in order,
  -- joined back up here
  let mut tracks : List (Nat × String × Array LonLat) := []
  for f in features do
    let props := (f.getObjVal? "properties").toOption.getD Json.null
    if (match props.getObjVal? "crayon" >>= Json.getStr? with | .ok "track" => false | _ => true) then continue
    match props.getObjVal? "alignment" >>= Json.getStr?, props.getObjVal? "track" >>= Json.getNat? with
    | .ok owner, .ok n =>
      let coords := coordsOf ((f.getObjVal? "geometry").toOption.getD Json.null)
      tracks := match tracks.find? (fun (m, o, _) => m == n && o == owner) with
        | some (_, o, prev) => tracks.map fun (m, o', c) => if m == n && o' == owner then (m, o', c ++ coords.extract 1 coords.size) else (m, o', c)
        | none => tracks ++ [(n, owner, coords)]
    | _, _ => continue
  let mut failures := 0
  for (name, a) in as do
    for (atStart, ties) in [(true, a.ties.start), (false, a.ties.«end»)] do
      for (n, t) in ties do
        let (owner, coords) := match (tracks.find? fun (m, o, _) => m == n && o == name).orElse fun _ => tracks.find? (·.1 == n) with
          | some (_, o, c) => (o, c)
          | none => (name, #[])
        -- a branch's track runs beside its parent from the parent's end (or, `fromStart`, its start)
        let fromStart := match (as.get owner).divergesFrom with | some dv => dv.fromStart | none => true
        let endAtStart := if owner == name || fromStart then atStart else !atStart
        let (pEnd, pIn) := if endAtStart then (coords[0]!, coords[BASELINE]!) else (coords.back!, coords[coords.size - 1 - BASELINE]!)
        let e := toXY pEnd
        let ours := segmentBearing pIn pEnd
        let slopeDiff (b : Float) : Float := Float.abs (fmod (ours - b + deg90) deg180 - deg90)   -- way direction is arbitrary
        let (d, dbrg) := match t.node with
          | some node =>
            -- the reference track: exactly the node, and the slope of the way segment our tangent runs along
            let pts := osm.wayNodes t.way; let i := osm.nodeIndex t.way node
            let adjacent := (if i + 1 < pts.size then [(pts[i]!, pts[i + 1]!)] else []) ++ (if i > 0 then [(pts[i - 1]!, pts[i]!)] else [])
            (dist e (toXY node), fmin (adjacent.map fun (p, q) => slopeDiff (segmentBearing p q)) 0.0)
          | none =>
            let hit := nearestOnWay ctx t.way e
            (hit.dist, slopeDiff hit.bearing)
        let exact := t.node.isSome || t.tail
        let ok := d <= (if exact then TOL_M else TOL_M_OTHER) && dbrg <= (if exact then TOL_DEG else TOL_DEG_OTHER)
        if !ok && !t.reportOnly then failures := failures + 1
        let which := if atStart then "start" else "end"
        let what := if t.node.isSome then "on node" else "on way"
        let status := if ok then "ok  " else if t.reportOnly then "note" else "FAIL"
        IO.println s!"{status} {name} {which} track {n} {what} {t.way}: off by {fixed d 4} m, slope off by {fixed dbrg 4}°"
  return if failures > 0 then 1 else 0

end Crayon.Test
