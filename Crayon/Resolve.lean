import Lean.Data.Json
import Crayon.Design
import Crayon.Geometry
import Crayon.JsonOut
/-! The design with its fitted numbers filled in from fit.json (or guesses before the fitter
has run), and writing the fitted numbers back. -/
namespace Crayon
open Lean

structure RDivergence where
  alignment : String
  near : LonLat
  chainage : Float
  tracks : Nat
  side : Side
  reverse : Bool
  fromStart : Bool
deriving Repr, Inhabited

structure RAlignment where
  start : LonLat
  bearing : Float
  heading : Option Float
  tracks : Nat
  ties : Ties
  divergesFrom : Option RDivergence
  elements : List Element
  levels : List (LonLat × Level)
  kind : Option Kind
  switchAtEnd : Bool
  bufferAtStart : Option Bool
  bufferAtEnd : Option Bool
deriving Repr, Inhabited

abbrev Alignments := List (String × RAlignment)

def Alignments.get (as : Alignments) (name : String) : RAlignment :=
  match as.find? (·.1 == name) with
  | some (_, a) => a
  | none => panic! s!"no alignment {name}"

def Alignments.set (as : Alignments) (name : String) (a : RAlignment) : Alignments :=
  as.map fun (n, b) => if n == name then (n, a) else (n, b)

def Alignments.modify (as : Alignments) (name : String) (f : RAlignment → RAlignment) : Alignments :=
  as.set name (f (as.get name))

/-- the alignment a branch diverges from, if any: (its name, the branch) -/
def Alignments.branchOf (as : Alignments) (parent : String) : Option (String × RAlignment) :=
  as.find? fun (_, a) => match a.divergesFrom with | some d => d.alignment == parent | none => false

/-- stand-ins for fitted values before the fitter has run (it starts its solvers from these) -/
def guessTangent : Float := 300.0
def guessArc : Float := 300.0
def guessRadius : Float := 500.0


private def jf (j : Json) (k : String) : Option Float :=
  match j.getObjVal? k >>= Json.getNum? with | .ok n => some n.toFloat | _ => none

private def resolveElement (d : DesignElement) (fe : Json) : Element :=
  match d with
  | .tangent t => .tangent (match t with | .val x => x | .fit => (jf fe "tangent").getD guessTangent)
  | .curve r ls arc =>
    let radius := match r with
      | .val x => (jf fe "radius").getD x     -- the design may give a magnitude and leave the sign to the fit
      | .fit => (jf fe "radius").getD guessRadius
    let arc := match arc with | .val x => x | .fit => (jf fe "arc").getD guessArc
    .curve radius ls arc

def resolve (design : List (String × Alignment)) (fit : Json) : Alignments :=
  design.map fun (name, d) =>
    let f := (fit.getObjVal? name).toOption.getD Json.null
    let fes : Array Json := match f.getObjVal? "elements" with | .ok (Json.arr a) => a | _ => #[]
    let start : LonLat := match d.start with
      | some p => p
      | none => match f.getObjVal? "start" with
        | .ok (Json.arr #[a, b]) => ⟨(a.getNum?.toOption.map (·.toFloat)).getD 0.0, (b.getNum?.toOption.map (·.toFloat)).getD 0.0⟩
        | _ => ⟨0.0, 0.0⟩
    let bearing := match d.bearing with | .val x => x | .fit => (jf f "bearing").getD 0.0
    let div := d.divergesFrom.map fun dv => {
      alignment := dv.alignment, near := dv.near, tracks := dv.tracks, side := dv.side, reverse := dv.reverse, fromStart := dv.fromStart
      chainage := match dv.chainage with | .val x => x | .fit => (jf f "at").getD (-1.0) }   -- -1: not yet fitted
    let elements := d.elements.zipIdx.map fun (de, i) => resolveElement de (fes.getD i Json.null)
    (name, { start, bearing, heading := d.heading, tracks := d.tracks, ties := d.ties, divergesFrom := div, elements, levels := d.levels, kind := d.kind, switchAtEnd := d.switchAtEnd, bufferAtStart := d.bufferAtStart, bufferAtEnd := d.bufferAtEnd })

def loadAlignments (design : List (String × Alignment)) (fitFile : System.FilePath) : IO Alignments := do
  let fit ← if ← fitFile.pathExists then
      IO.ofExcept (Json.parse (← IO.FS.readFile fitFile))
    else pure Json.null
  return resolve design fit

/-- the fitted numbers of `as` (those `fit` in the design, and any curve radius the fit changed) -/
def writeFit (design : List (String × Alignment)) (fitFile : System.FilePath) (as : Alignments) : IO Unit := do
  let entries := design.map fun (name, d) =>
    let a := as.get name
    let fields :=
      (match d.start with | none => [("start", J.arr [J.float a.start.lon 7, J.float a.start.lat 7])] | some _ => []) ++
      (match d.bearing with | .fit => [("bearing", J.float a.bearing 4)] | _ => []) ++
      (match d.divergesFrom, a.divergesFrom with
        | some dv, some rv => (match dv.chainage with | .fit => [("at", J.float rv.chainage 3)] | _ => [])
        | _, _ => []) ++
      [("elements", J.arr (d.elements.zip a.elements |>.map fun (de, e) =>
        match de, e with
        | .tangent .fit, .tangent t => J.obj [("tangent", J.float t 3)]
        | .curve dr _ darc, .curve r _ arc =>
          J.obj ((if (match dr with | .fit => true | .val x => x != r) then [("radius", J.float r 3)] else []) ++
                 (if (match darc with | .fit => true | .val x => x != arc) then [("arc", J.float arc 3)] else []))
        | _, _ => J.obj []))]
    (name, J.obj fields)
  IO.FS.writeFile fitFile ((J.obj entries).renderPretty ++ "\n")

end Crayon
