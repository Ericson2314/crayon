import Lean.Data.Json
import Crayon.Basic
import Crayon.Spec
/-! Fetching the data crayons are drawn from, over HTTP with `curl` (Lean has no HTTP client
of its own):

- `crayon fetch-osm <out.json> <south> <west> <north> <east>`, or `crayon fetch-osm
  <out.json> --around <guide.json> [margin metres, default 400]`: a crayon's OSM extract from
  Overpass, the railway ways in a bounding box (rail, light rail, subway; disused and
  abandoned track; and lines under construction or proposed: the snapshots of what an overlay
  removes) as the raw Overpass JSON (`out geom`); `--around` takes a guide line's bounding box
  grown by the margin.
- `crayon abb fetch <dir>`: A Better Billion (NYU Marron Institute's Transit Costs Project,
  transitcosts.com/a-better-billion.html), its lines and stations, from the ArcGIS layers
  behind the report's story map, as GeoJSON (WGS84) in `<dir>`.
- `crayon abb lines <dir>`: its lines; `crayon abb guide <dir> <name> [reverse]`: a line's
  drawn points, `[[lon, lat], ...]`, a guide for `crayon plan`; `crayon abb stations <dir>
  <guide.json> [metres, default 150]`: the stations that near a guide, in order along it, as
  Lean `Station`s. -/
namespace Crayon.Fetch
open Lean

/-- `curl` with the user agent Overpass asks for; its output, or the error -/
def curl (args : Array String) : IO (Except String String) := do
  let out ← IO.Process.output { cmd := "curl", args := #["-sS", "--fail", "--max-time", "600", "-A", "crayon-tool/1"] ++ args }
  return if out.exitCode == 0 then .ok out.stdout else .error out.stderr.trim

def overpassServers : List String :=
  ["https://overpass-api.de/api/interpreter", "https://maps.mail.ru/osm/tools/overpass/api/interpreter"]

/-- an Overpass query's answer. Overpass is often busy, so it retries, alternating instances. -/
def overpass (query : String) : IO String := do
  for _ in [0:12] do
    for url in overpassServers do
      match ← curl #["--data-urlencode", s!"data={query}", url] with
      | .ok body =>
        if (Json.parse body).toOption.isSome then return body
        IO.eprintln s!"retry {url}: not JSON"
      | .error e => IO.eprintln s!"retry {url}: {e}"
      IO.sleep 20000
  throw (IO.userError "Overpass failed")

def num? (j : Json) : Option Float := (j.getNum?.toOption).map (·.toFloat)
def lonLat? (j : Json) : Option LonLat := do
  let a ← j.getArr?.toOption
  return ⟨← num? (← a[0]?), ← num? (← a[1]?)⟩
def loadPoints (path : System.FilePath) : IO (Array LonLat) := do
  let j ← IO.ofExcept (Json.parse (← IO.FS.readFile path))
  return ((j.getArr?.toOption).getD #[]).filterMap lonLat?

def fetchOsm (args : List String) : IO Unit := do
  let (out, s, w, n, e) ← match args with
    | [out, "--around", guide] => around out guide 400.0
    | [out, "--around", guide, m] => around out guide (m.toNat?.map Nat.toFloat |>.getD 400.0)
    | [out, s, w, n, e] =>
      let f (x : String) : IO Float := match (Json.parse x).toOption.bind num? with
        | some v => pure v | none => throw (IO.userError s!"not a number: {x}")
      pure (out, ← f s, ← f w, ← f n, ← f e)
    | _ => throw (IO.userError "usage: crayon fetch-osm <out.json> <south> <west> <north> <east> | <out.json> --around <guide.json> [metres]")
  let q := s!"[out:json][timeout:300];way[\"railway\"~\"^(rail|light_rail|subway|disused|abandoned|construction|proposed)$\"]({fixed s 5},{fixed w 5},{fixed n 5},{fixed e 5});out geom;"
  let body ← overpass q
  IO.FS.writeFile out body
  let count := ((Json.parse body).toOption.bind fun j => (j.getObjVal? "elements" >>= Json.getArr?).toOption).map (·.size)
  IO.println s!"{out}: {count.getD 0} ways"
where
  around (out guide : String) (margin : Float) : IO (String × Float × Float × Float × Float) := do
    let pts ← loadPoints guide
    if pts.isEmpty then throw (IO.userError s!"no points in {guide}")
    let lat := pts.foldl (· + ·.lat) 0.0 / pts.size.toFloat
    let dlat := margin / 111320.0; let dlon := margin / (111320.0 * Float.cos (radians lat))
    let lats := pts.toList.map (·.lat); let lons := pts.toList.map (·.lon)
    return (out, fmin lats 0.0 - dlat, fmin lons 0.0 - dlon, fmax lats 0.0 + dlat, fmax lons 0.0 + dlon)

/-- `crayon <name> fetch-platforms`: the existing railway platforms within the crayon's
`transferRadius` (or 200 m) of its stations, into its `osm_platforms.json`, for the transfer
outlines; and the buffer stops and switches within 30 m of its tie nodes, into its
`osm_nodes.json` -/
def fetchPlatforms (c : Crayon) : IO Unit := do
  let r := if c.transferRadius > 0.0 then c.transferRadius else 200.0
  let arounds := c.stations.map fun s => s!"(around:{fixed r 0},{fixed s.near.lat 7},{fixed s.near.lon 7})"
  let q := "[out:json][timeout:300];(" ++ String.join (arounds.map fun a =>
      s!"way[\"railway\"=\"platform\"]{a};way[\"public_transport\"=\"platform\"][~\"^(train|subway|light_rail)$\"~\"yes\"]{a};") ++ ");out geom;"
  let body ← overpass q
  IO.FS.writeFile (c.path "osm_platforms.json") body
  let count := ((Json.parse body).toOption.bind fun j => (j.getObjVal? "elements" >>= Json.getArr?).toOption).map (·.size)
  IO.println s!"{c.path "osm_platforms.json"}: {count.getD 0} platforms"
  -- the buffer stops and switches by the ties, for the export's switches and the buffer stops
  -- it takes away where a track is extended
  let ties := c.alignments.flatMap fun (_, a) => (a.ties.start ++ a.ties.«end»).filterMap (·.2.node)
  unless ties.isEmpty do
    let q := "[out:json][timeout:300];(" ++ String.join (ties.map fun p =>
        s!"node[\"railway\"~\"^(buffer_stop|switch)$\"](around:30,{fixed p.lat 7},{fixed p.lon 7});") ++ ");out;"
    let body ← overpass q
    IO.FS.writeFile (c.path "osm_nodes.json") body
    let n := ((Json.parse body).toOption.bind fun j => (j.getObjVal? "elements" >>= Json.getArr?).toOption).map (·.size)
    IO.println s!"{c.path "osm_nodes.json"}: {n.getD 0} buffer stops and switches"

-- --- A Better Billion ---

def abbService : String := "https://services6.arcgis.com/OO2s4OoyCZkYJ6oE/arcgis/rest/services"
def abbLines : List String := ["abb_current_line", "abb_ph1_line", "abb_ph2a_lines", "abb_ph3a_lines", "abb_ph4_line"]
def abbPoints : List String := ["abb_current_point", "abb_ph1_point", "abb_ph2_point", "abb_ph3_point", "abb_ph4_point"]

def abbFeatures (dir : System.FilePath) (layers : List String) : IO (List (String × Json)) := do
  let mut out := []
  for layer in layers do
    let j ← IO.ofExcept (Json.parse (← IO.FS.readFile (dir / s!"{layer}.geojson")))
    for f in (← IO.ofExcept (j.getObjVal? "features" >>= Json.getArr?)) do
      out := out ++ [(layer, f)]
  return out

def featureName (f : Json) : String :=
  ((f.getObjVal? "properties" >>= (·.getObjValAs? String "Name")).toOption.getD "").trim

/-- a line feature's parts (a LineString is one) -/
def parts (f : Json) : List (Array LonLat) :=
  match (f.getObjVal? "geometry").toOption with
  | none => []
  | some g =>
    let cs := ((g.getObjVal? "coordinates" >>= Json.getArr?).toOption).getD #[]
    if (g.getObjValAs? String "type").toOption == some "LineString" then [cs.filterMap lonLat?]
    else cs.toList.map fun p => ((p.getArr?.toOption).getD #[]).filterMap lonLat?

def pointJson (p : LonLat) : String := s!"[{shortest p.lon 8}, {shortest p.lat 8}]"

/-- a station's name as a Lean identifier: its words capitalised and run together, the first
lower-case -/
def ident (name : String) : String :=
  let words := (String.map (fun c => if c.isAlphanum then c else ' ') name).splitOn " " |>.filter (!·.isEmpty)
  let s := String.join (words.map String.capitalize)
  if s.isEmpty then "station" else s.decapitalize

def abb (args : List String) : IO Unit := do
  match args with
  | ["fetch", dir] =>
    IO.FS.createDirAll dir
    for layer in abbLines ++ abbPoints do
      let url := s!"{abbService}/{layer}/FeatureServer/0/query?where=1%3D1&outFields=*&outSR=4326&f=geojson"
      let body ← IO.ofExcept ((← curl #[url]).mapError (s!"{layer}: " ++ ·))
      IO.FS.writeFile (System.FilePath.mk dir / s!"{layer}.geojson") body
      let n := ((Json.parse body).toOption.bind fun j => (j.getObjVal? "features" >>= Json.getArr?).toOption).map (·.size)
      IO.println s!"{layer} {n.getD 0}"
  | ["lines", dir] =>
    for (layer, f) in ← abbFeatures dir abbLines do
      for p in parts f do
        if h : 0 < p.size then
          IO.println s!"{layer}\t{featureName f}\t{p.size} points\t{pointJson p[0]} -> {pointJson p.back!}"
  | "guide" :: dir :: name :: rest =>
    let some (_, f) := (← abbFeatures dir abbLines).find? (featureName ·.2 == name)
      | throw (IO.userError s!"no line {name}")
    let pts := (parts f).foldl (· ++ ·) #[]
    let pts := if rest == ["reverse"] then pts.reverse else pts
    IO.println ("[" ++ ", ".intercalate (pts.toList.map pointJson) ++ "]")
  | "stations" :: dir :: guide :: rest =>
    let maxDist := (rest.head?.bind fun m => (Json.parse m).toOption.bind num?).getD 150.0
    let g ← loadPoints guide
    if g.size < 2 then throw (IO.userError s!"no guide in {guide}")
    let m := 111320.0 * Float.cos (radians g[0]!.lat)
    let xy (p : LonLat) : XY := ⟨p.lon * m, p.lat * 111320.0⟩
    let G := g.map xy
    let chain := (List.range (G.size - 1)).foldl (fun acc k => acc.push (acc.back! + dist G[k]! G[k + 1]!)) #[0.0]
    let mut found : Array (Float × Float × String × LonLat × String) := #[]
    for (layer, f) in ← abbFeatures dir abbPoints do
      let some c := (f.getObjVal? "geometry" >>= (·.getObjVal? "coordinates")).toOption.bind lonLat? | continue
      let p := xy c
      let mut best : Option (Float × Float) := none
      for k in [0:G.size - 1] do
        let a := G[k]!; let b := G[k + 1]!
        let dx := b.x - a.x; let dy := b.y - a.y; let L2 := max (dx * dx + dy * dy) 1e-9
        let t := max 0.0 (min 1.0 (((p.x - a.x) * dx + (p.y - a.y) * dy) / L2))
        let d := hypot (a.x + t * dx - p.x) (a.y + t * dy - p.y)
        if best.all (d < ·.2) then best := some (chain[k]! + t * Float.sqrt L2, d)
      if let some (s, d) := best then
        if d <= maxDist then found := found.push (s, d, featureName f, c, layer)
    for (s, d, name, c, layer) in found.qsort (·.1 < ·.1) do
      IO.println s!"-- {layer}, {fixed d 0} m off the guide, at {fixed s 0} m"
      IO.println s!"def {ident name} : Station := \{\n  name := \"{name}\"\n  on := \"line\"\n  near := ⟨{fixed c.lon 6}, {fixed c.lat 6}⟩\n  length := 183\n  platforms := sides\n  edgeGap := 1.6\n}\n"
  | _ => throw (IO.userError "usage: crayon abb fetch <dir> | lines <dir> | guide <dir> <name> [reverse] | stations <dir> <guide.json> [metres]")

end Crayon.Fetch
