import Crayon.Basic
/-! The local metre frame: east/north metres around a design point of the crayon, fine at the
scale of a few kilometres, and the lateral track offsets in a band. -/
namespace Crayon

structure Frame where
  lon0 : Float
  lat0 : Float
  mLon : Float
  mLat : Float
deriving Inhabited

def Frame.ofOrigin (origin : LonLat) : Frame :=
  { lon0 := origin.lon, lat0 := origin.lat, mLat := 111320.0, mLon := 111320.0 * Float.cos (radians origin.lat) }

def Frame.toXY (fr : Frame) (p : LonLat) : XY := ⟨(p.lon - fr.lon0) * fr.mLon, (p.lat - fr.lat0) * fr.mLat⟩
/-- back to degrees, to 8 decimals (about 1 mm) -/
def Frame.toLonLat (fr : Frame) (p : XY) : LonLat := ⟨roundTo (fr.lon0 + p.x / fr.mLon) 8, roundTo (fr.lat0 + p.y / fr.mLat) 8⟩
/-- bearing of the way segment from a to b -/
def Frame.segmentBearing (fr : Frame) (a b : LonLat) : Float := segmentBearingXY (fr.toXY a) (fr.toXY b)

/-- the lateral offsets of `count` tracks in a band, left positive -/
def offsets (spacing : Float) (count : Nat) : List Float :=
  (List.range count).map fun i => (i.toFloat - (count - 1).toFloat / f2) * spacing

end Crayon
