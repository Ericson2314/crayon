import Crayon.Basic
/-! What a design is made of: a railway horizontal alignment per line (a start point and
bearing, then tangents and curves; a curve is spiral-in, circular arc, spiral-out, Euler
spirals, so curvature ramps linearly; its radius is signed, positive turning left), the
ties to existing track, a station, loose extras. Lengths in metres, bearings in degrees
clockwise from north.

A design is what is chosen. Numbers that follow from it (where the ties put the start, the
curve arcs and tangent lengths that land on them, the divergence chainage) are `fit`, solved
by the fitter into the crayon's fit.json; `Crayon.Resolve` merges the two. -/
namespace Crayon

/-- whether track is in tunnel, on the surface, or on a bridge (a flyover); the map draws each
its own way -/
inductive Level | tunnel | surface | bridge
deriving Repr, Inhabited, DecidableEq

/-- what kind of railway a line is, which is how the map styles its tracks and stations:
main-line rail (the default), a subway, light rail, or a tram (streetcar) -/
inductive Kind | rail | subway | lightRail | tram
deriving Repr, Inhabited, DecidableEq

/-- a design number that the fit solves, or one that is chosen -/
inductive Fittable
  | fit
  | val (x : Float)
deriving Repr, Inhabited

instance : OfScientific Fittable := ⟨fun m s e => .val (OfScientific.ofScientific m s e)⟩
instance : OfNat Fittable n := ⟨.val n.toFloat⟩
instance : Neg Fittable := ⟨fun | .val x => .val (-x) | .fit => .fit⟩

inductive DesignElement
  | tangent (length : Fittable)
  | curve (radius : Fittable) (spiral : Float) (arc : Fittable)
deriving Repr, Inhabited

/-- where one of our tracks joins an existing OSM track: a way, and for the reference track
the exact node. `tail`: at a through alignment's end, the track leaves the band on a curve
and tangent (the ladder) onto its own way, at least `leave` metres before the end, and with
`beside` first swinging onto a line parallel to those existing ways. -/
structure Tie where
  way : Nat
  node : Option LonLat := none
  tail : Bool := false
  leave : Float := 0.0
  beside : List Nat := []
  /-- the test reports this tie but does not fail on it (the existing track is mapped roughly) -/
  reportOnly : Bool := false
  /-- at a through alignment's end, the reference track lands not on the way's line but this
  far to its left (in the alignment's direction); with `tail`, the tail then brings it onto
  the way at the node -/
  offset : Float := 0.0
deriving Repr, Inhabited

structure Ties where
  start : List (Nat × Tie) := []   -- track number → tie
  «end» : List (Nat × Tie) := []
deriving Repr, Inhabited

/-- which side of the parent's band a branch's tracks lie on, in the parent's direction of travel -/
inductive Side | right | left
deriving Repr, Inhabited, DecidableEq

structure Divergence where
  alignment : String
  near : LonLat          -- where the connection leaves the main alignment
  chainage : Fittable    -- exact divergence chainage, metres
  tracks : Nat           -- its own tracks, numbered after the main line's
  side : Side            -- beside the parent's outermost track on this side
  reverse : Bool         -- runs the other way along the parent
  /-- the branch's tracks run beside the parent from the parent's start to the divergence
  (rather than from its end), and its own elements carry on in the parent's direction -/
  fromStart : Bool := false
deriving Repr, Inhabited

structure Alignment where
  start : Option LonLat := none   -- none: from the start tie
  bearing : Fittable := .fit
  /-- roughly which way the alignment sets off (degrees clockwise from north), so the fit knows
  which way along the start tie's way it leaves; needed when the way's own direction is the
  other way -/
  heading : Option Float := none
  tracks : Nat
  ties : Ties := {}
  divergesFrom : Option Divergence := none
  elements : List DesignElement
  /-- where the tracks change level (a portal, a bridge abutment): from each point on, in
  order along the alignment, the tracks are at that level; before the first they are at the
  crayon's `level` -/
  levels : List (LonLat × Level) := []
  /-- the kind of railway, if not the crayon's -/
  kind : Option Kind := none
  /-- the alignment ends in a turnout onto the existing track (its last curve is the turnout's
  lead curve): the export draws a switch where that curve meets the track -/
  switchAtEnd : Bool := false
  /-- whether its tracks end in buffer stops at its start, and at its end; `none`: they do where
  the alignment ties onto nothing there and no other alignment of the crayon carries on from it
  (say `some false` where another crayon carries on) -/
  bufferAtStart : Option Bool := none
  bufferAtEnd : Option Bool := none
deriving Repr, Inhabited

/-- a platform: a side platform `outside` a track, or an island `between` two -/
structure Platform where
  ref : String
  outside : Option Nat := none
  between : Option (Nat × Nat) := none
  width : Float
deriving Repr, Inhabited

/-- the existing right of way the station sits over: the CSX track (future IBX) and the BQE
beside it (to be demolished), and how many tracks the band has there -/
structure Over where
  way : Nat
  road : String
  tracks : Nat
deriving Repr, Inhabited

/-- a platform on an existing line at a transfer station: beside the track made of `ways`
joined end to end, on its `side` in the first way's mapped direction, centred at the point
of it nearest `centre` -/
structure TransferPlatform where
  ref : String
  ways : List Nat
  side : Side
  centre : LonLat
  length : Float
  width : Float
deriving Repr, Inhabited

structure Station where
  name : String
  on : String
  near : LonLat            -- centre
  length : Float           -- platform length, metres
  platforms : List Platform
  edgeGap : Float          -- platform edge to track centreline, metres
  taper : Float := 0.0     -- metres over which tracks move to their station spacing
  /-- the corridor the station sits over, if the fit is to centre the band on it and land the
  curve after it on a line (the Jackson Heights fit) -/
  over : Option Over := none
  bendAfterDivergence : Float := 0.0   -- metres north of the divergence before the bend starts
  tangentMargin : Float := 20.0   -- straight track past the platform ends
  /-- platforms on the existing line crossed here, for the transfer -/
  transfer : List TransferPlatform := []
  /-- other stations this one is an interchange with (their positions), such as another line's
  station at the same place: the export draws the stop area outline around them all, as the map
  does around a stop area group's stations -/
  groupedWith : List LonLat := []
deriving Repr, Inhabited

/-- loose pieces of new track that are not part of an alignment: fix-ups in the existing
throat, drawn as proposed track -/
inductive Extra
  /-- from `fromNode` on `fromWay` (walked backwards with `reverse`), `after` metres of straight,
  then a curve and tangent onto `toNode` of `toWay` -/
  | join (name : String) (fromWay : Nat) (fromNode : LonLat) (reverse : Bool) (after : Option Float)
         (atNode : Bool) (toWay : Nat) (toNode : LonLat)
  /-- existing ways chained end to end, optionally only `between` two nodes -/
  | along (name : String) (ways : List Nat) (between : Option (LonLat × LonLat))
  /-- existing ways redrawn as they are but out of revenue service (with the crayon's `replaced`
  removing the originals, since the overlay cannot change an existing way's tags): drawn as
  present track of no usage with this `service` (`crossover`, `siding`, `spur`, `yard`), which
  the map styles as a thin service track -/
  | nonRevenue (name : String) (ways : List Nat) (service : String)
  /-- existing ways converted to the crayon's kind (light rail made subway, say), each redrawn
  on its own geometry as present track of that kind, keeping its OSM `service` (yard, siding,
  crossover); the crayon's `replaced` removes the originals -/
  | converted (name : String) (ways : List Nat)
deriving Repr, Inhabited

end Crayon
