import Lean.Data.Json
import Std.Data.HashMap
import Crayon.Basic
/-! The OpenStreetMap data: railway ways and stations (osm_rail.json) and the roads
(osm_roads.json), Overpass exports with each way's geometry. -/
namespace Crayon
open Lean

structure Way where
  id : Nat
  tags : List (String × String)
  geometry : Array LonLat
deriving Inhabited

def Way.tag (w : Way) (k : String) : Option String := (w.tags.find? (·.1 == k)).map (·.2)

/-- a node exported on its own (a station, a stop position), with its tags -/
structure Node where
  id : Nat
  tags : List (String × String)
  pos : LonLat
deriving Inhabited

structure OsmData where
  ways : Std.HashMap Nat Way
  order : Array Nat   -- way ids in file order
  nodes : Std.HashMap Nat Node

def getFloat (j : Json) : Except String Float := do
  let n ← j.getNum?
  return n.toFloat

/-- an element's tags, by key -/
def parseTags (j : Json) : List (String × String) :=
  match j.getObjVal? "tags" with
  | .ok (Json.obj t) => (t.foldl (fun acc k v => match v with | .str s => (k, s) :: acc | _ => acc) []).reverse
  | _ => []

def parseWay (j : Json) : Except String Way := do
  let id ← j.getObjVal? "id" >>= Json.getNat?
  let tags := parseTags j
  let geom ← match j.getObjVal? "geometry" with
    | .ok (Json.arr g) => g.mapM fun p => do
        let lon ← p.getObjVal? "lon" >>= getFloat
        let lat ← p.getObjVal? "lat" >>= getFloat
        pure (⟨lon, lat⟩ : LonLat)
    | _ => pure #[]
  return { id, tags, geometry := geom }

def parseNode (j : Json) : Except String Node := do
  let id ← j.getObjVal? "id" >>= Json.getNat?
  let lon ← j.getObjVal? "lon" >>= getFloat
  let lat ← j.getObjVal? "lat" >>= getFloat
  return { id, tags := parseTags j, pos := ⟨lon, lat⟩ }

def loadOsm (path : System.FilePath) : IO OsmData := do
  let text ← IO.FS.readFile path
  let j ← IO.ofExcept (Json.parse text)
  let els ← IO.ofExcept (j.getObjVal? "elements" >>= Json.getArr?)
  let mut ways : Std.HashMap Nat Way := {}
  let mut order : Array Nat := #[]
  let mut nodes : Std.HashMap Nat Node := {}
  for el in els do
    match el.getObjVal? "type" >>= Json.getStr? with
    | .ok "way" =>
      let w ← IO.ofExcept (parseWay el)
      ways := ways.insert w.id w
      order := order.push w.id
    | .ok "node" =>
      let n ← IO.ofExcept (parseNode el)
      nodes := nodes.insert n.id n
    | _ => pure ()
  return { ways, order, nodes }

def OsmData.way (d : OsmData) (id : Nat) : Way :=
  match d.ways[id]? with
  | some w => w
  | none => panic! s!"way {id} is not in the OSM data"

def OsmData.wayNodes (d : OsmData) (id : Nat) : Array LonLat := (d.way id).geometry

/-- index of the way node closest to `node`; must be within about 1 m -/
def OsmData.nodeIndex (d : OsmData) (id : Nat) (node : LonLat) : Nat :=
  let pts := d.wayNodes id
  let i := argmin pts (fun p => p.dist node)
  if pts[i]!.dist node > 1e-5 then panic! s!"node {node} is not on way {id}" else i

end Crayon
