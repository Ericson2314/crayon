import Crayon.Resolve
import Crayon.Osm
import Crayon.Frame
/-! The existing tracks the proposal replaces (hidden under the overlay): every LIRR Main Line
and Port Washington Branch way between the Jackson Heights start ties and the Harold end
ties, plus the pieces at Harold that the new junction does away with. -/
namespace Crayon

def replacedWays (osm : OsmData) (as : Alignments) : List Nat := Id.run do
  let main := as.get "lirr-main"; let pw := as.get "lirr-pw"
  let ties (a : RAlignment) (start : Bool) : List Tie := (if start then a.ties.start else a.ties.«end»).map (·.2)
  let tieWays := as.foldl (fun acc (_, a) => acc ++ (ties a true ++ ties a false).map (·.way)) []
  let xOf (ts : List Tie) : Float := fmin (ts.filterMap fun t => t.node.map fun n => (toXY n).x) 0.0
  -- the existing corridor ends where the tails land: the reference tie's node (the ML 1 and
  -- ML 2 tails land further west, on their own lines, which are listed by hand below),
  let west := match (main.ties.«end».find? (·.1 == 4)).bind (·.2.node) with
    | some n => (toXY n).x | none => 0.0
  -- and starts at the start ties (Main Line) / the Port Washington ties (the branch)
  let eastMain := xOf (ties main true)
  let eastPw := xOf (ties pw false)
  let mut replaced : List Nat := []
  for id in osm.order do
    let w := osm.way id
    if w.tag "railway" != some "rail" then continue
    let line := (w.tag "ref").getD ((w.tag "name").getD "")
    let east : Option Float :=
      if w.tag "operator" == some "Long Island Rail Road" then
        if line == "MLN" || line == "LIRR Main Line" then some eastMain
        else if line == "PWS" then some eastPw else none
      else if w.tag "operator" == none && w.tag "service" == some "crossover" then some eastMain   -- untagged crossovers between those tracks
      else none
    match east with
    | none => continue
    | some east =>
      let xs := w.geometry.toList.map fun p => (toXY p).x
      if !xs.isEmpty && fmin xs 0.0 >= west - 1.0 && fmax xs 0.0 <= east + 1.0 && !tieWays.contains id then
        replaced := id :: replaced
  -- the eastern tie ways (the Main Line's start, the Port Washington end) run on west of their
  -- tie nodes into the replaced stretch, so they go too; the export redraws their kept parts
  -- east of the ties
  replaced := replaced ++ (ties main true).map (·.way) ++ (ties pw false).map (·.way)
  -- Harold: the tails of tracks 1 and 2 land at the west ends of their tie ways, so those ways
  -- and the ML 1 / ML 2 pieces between them and the bridge are east of the new tracks; the MOW
  -- spur is redrawn as ML 4; ML 4 from 8's old merge to the MOW goes; D and terminal track 8
  -- east of the new Y go (their ways span the Y, so the parts that stay are redrawn)
  replaced := replaced ++ [1024878682, 1024878683, 1024878686,   -- tie ways whose node is their west end
                           46746230, 339978555,                  -- old ML 1 / ML 2 from there to the bridge
                           339978534, 339978529, 1024878681,     -- MOW spur
                           339978557, 1024878680, 1024878679,    -- ML 4 from 8's old merge to the MOW
                           247955456, 565313987]                 -- D and 8 east of the Y
  return (replaced.eraseDups.toArray.qsort (· < ·)).toList

end Crayon
