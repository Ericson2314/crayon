import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Flushing
Avenue streetcar, 11.9 km, a branch of the Brooklyn Bridge trunk: from the bridge along Sands
Street and Navy Street onto Flushing Avenue, past the Navy Yard and through Williamsburg and
Bushwick into Queens, then along Grand Avenue through Maspeth to Queens Boulevard. One of the
plan's 278 km of streetcars, drawn on its map as a black-and-white dotted line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street; the
start at the Brooklyn end of the Brooklyn Bridge, where the trunk the plan carries over the
bridge (elevated, subway-surface style) is drawn to by its own crayon; the run along Grand
Avenue in Queens is drawn here too, as one line with the Brooklyn part. -/
namespace StreetcarFlushingAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.9894385, 40.700371⟩
  bearing := 105.18
  tracks := 2
  bufferAtStart := some false   -- carries on from the Brooklyn Bridge trunk
  elements := [
    .tangent 101.446,
    .curve 600 20 85.517,   -- left 10.1°
    .tangent 183.982,
    .curve 600 20 23.367,   -- left 4.1°
    .tangent 258.633,
    .curve (-25) 10 30.117,   -- right 91.9°
    .tangent 101.650,
    .curve 25 10 29.180,   -- left 89.8°
    .tangent 1191.290,
    .curve 400 10 94.842,   -- left 15.0°
    .tangent 640.714,
    .curve (-600) 20 13.561,   -- right 3.2°
    .tangent 1203.448,
    .curve 600 20 75.861,   -- left 9.2°
    .tangent 590.170,
    .curve 600 20 78.479,   -- left 9.4°
    .tangent 647.842,
    .curve 200 10 66.564,   -- left 21.9°
    .tangent 463.677,
    .curve 600 20 15.233,   -- left 3.4°
    .tangent 280.696,
    .curve (-400) 10 93.886,   -- right 14.9°
    .tangent 25.194,
    .curve (-400) 10 86.932,   -- right 13.9°
    .tangent 114.720,
    .curve 400 10 97.108,   -- left 15.3°
    .tangent 217.457,
    .curve 600 20 97.064,   -- left 11.2°
    .tangent 139.802,
    .curve (-400) 10 93.194,   -- right 14.8°
    .tangent 227.149,
    .curve 600 20 19.367,   -- left 3.8°
    .tangent 664.523,
    .curve (-600) 20 33.202,   -- right 5.1°
    .tangent 412.476,
    .curve 600 20 33.923,   -- left 5.1°
    .tangent 245.272,
    .curve (-600) 20 30.336,   -- right 4.8°
    .tangent 108.274,
    .curve 300 10 82.015,   -- left 17.6°
    .tangent 97.133,
    .curve (-80) 10 38.916,   -- right 35.0°
    .tangent 169.233,
    .curve 400 10 91.092,   -- left 14.5°
    .tangent 50.546,
    .curve 100 10 44.332,   -- left 31.1°
    .tangent 289.510,
    .curve (-200) 10 60.258,   -- right 20.1°
    .tangent 199.184,
    .curve (-150) 10 50.191,   -- right 23.0°
    .tangent 248.663]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "Gold Street" ⟨-73.982651, 40.699723⟩,
  stop "Nassau Street" ⟨-73.979922, 40.698224⟩,
  stop "North Portland Avenue" ⟨-73.976498, 40.698089⟩,
  stop "Vanderbilt Avenue" ⟨-73.970473, 40.697840⟩,
  stop "Washington Avenue" ⟨-73.967441, 40.697707⟩,
  stop "Williamsburg Street West" ⟨-73.962550, 40.698085⟩,
  stop "Bedford Avenue" ⟨-73.956423, 40.699047⟩,
  stop "Marcy Avenue" ⟨-73.949799, 40.699812⟩,
  stop "Whipple Street" ⟨-73.946023, 40.700249⟩,
  stop "Broadway" ⟨-73.941000, 40.700939⟩,
  stop "Bushwick Avenue" ⟨-73.936706, 40.701978⟩,
  stop "Forrest Street" ⟨-73.931669, 40.703565⟩,
  stop "Porter Avenue" ⟨-73.927846, 40.705068⟩,
  stop "Harrison Place" ⟨-73.923815, 40.707718⟩,
  stop "Seneca Avenue" ⟨-73.920566, 40.710725⟩,
  stop "Metropolitan Avenue" ⟨-73.914809, 40.714086⟩,
  stop "54th Street" ⟨-73.913262, 40.715067⟩,
  stop "Rust Street" ⟨-73.909333, 40.717904⟩,
  stop "60th Place" ⟨-73.905362, 40.720248⟩,
  stop "64th Street" ⟨-73.901274, 40.722761⟩,
  stop "Long Island Expressway" ⟨-73.896464, 40.725294⟩,
  stop "69th Lane" ⟨-73.893633, 40.726965⟩,
  stop "57th Avenue" ⟨-73.890510, 40.728963⟩,
  stop "80th Street" ⟨-73.884655, 40.732177⟩,
  stop "Haspel Street" ⟨-73.881895, 40.735031⟩,
  stop "Queens Boulevard" ⟨-73.878402, 40.736305⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-flushing-avenue"
  output := "streetcar_flushing_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9894385, 40.700371⟩   -- the start
  view := "14/40.65/-73.95"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarFlushingAvenue
