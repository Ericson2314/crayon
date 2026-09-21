import Crayon.Design
/-! The local metre frame: east/north metres around a design point (the main line's start tie
node), fine at this scale, and the lateral track offsets in a band. -/
namespace Crayon

def origin : LonLat :=
  match (lirrMain.ties.start.find? (·.2.node.isSome)).bind (·.2.node) with
  | some p => p
  | none => ⟨0.0, 0.0⟩

def LON0 : Float := origin.lon
def LAT0 : Float := origin.lat
def M_LAT : Float := 111320.0
def M_LON : Float := 111320.0 * Float.cos (radians LAT0)

def toXY (p : LonLat) : XY := ⟨(p.lon - LON0) * M_LON, (p.lat - LAT0) * M_LAT⟩
/-- back to degrees, to 8 decimals (about 1 mm) -/
def toLonLat (p : XY) : LonLat := ⟨roundTo (LON0 + p.x / M_LON) 8, roundTo (LAT0 + p.y / M_LAT) 8⟩

/-- bearing of the way segment from a to b -/
def segmentBearing (a b : LonLat) : Float := segmentBearingXY (toXY a) (toXY b)

/-- the lateral offsets of `count` tracks in a band, left positive -/
def offsets (count : Nat) : List Float :=
  (List.range count).map fun i => (i.toFloat - (count - 1).toFloat / 2.0) * trackSpacing

end Crayon
