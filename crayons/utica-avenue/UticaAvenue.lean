import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), first decade: the Utica Avenue subway, the
5 train south from Crown Heights under Utica Avenue through East Flatbush to Kings Plaza.

It leaves the IRT Eastern Parkway Line's express tracks (3 and 4, the lower level) where the
lower level begins west of Utica Avenue, curves south under the west end of the station onto
Utica Avenue, and runs under it to a terminal at Avenue U by Kings Plaza. The plan's drawn line
turns south inside the station; real track cannot, so the junction is moved west, where the
express level starts. Laid out by `crayon plan` along the plan's line (within 9 m of it); the
stations are the plan's.

Choices made without asking: side platforms of 183 m (600 ft); 150 m of tail track past
Kings Plaza. -/
namespace UticaAvenue
open Crayon

def line : Alignment := {
  heading := some 96   -- east, along the express tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 824272965, node := some ⟨-73.9342001, 40.6689550⟩ }),   -- the reference: express track 4, just past where the lower level begins
      (2, { way := 821671643, reportOnly := true })]                       -- express track 3 beside it (3.5 m)
  }
  elements := [
    .tangent 35.966,
    .curve (-180) 40 230.227,   -- right, under the west end of Utica Av station onto Utica Avenue
    .tangent 339.328,
    .curve 3000 60 184.671,     -- onto Utica Avenue's line
    .tangent 5267.698,          -- under Utica Avenue: Empire Boulevard to Avenue N
    .curve 220 40 39.965,       -- left, towards Kings Plaza
    .tangent 2.128,
    .curve 300 40 43.155,       -- left, onto Avenue U
    .tangent 502.246]           -- Kings Plaza, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Empire Boulevard" ⟨-73.931590, 40.663220⟩,
  station "Clarkson Avenue" ⟨-73.930967, 40.657369⟩,
  station "Church Avenue" ⟨-73.930388, 40.651704⟩,
  station "Clarendon Road" ⟨-73.929583, 40.644451⟩,
  station "Kings Highway–Utica Avenue" ⟨-73.928703, 40.635894⟩,   -- the IBX's Utica Avenue
  station "Flatlands Avenue" ⟨-73.927736, 40.626266⟩,
  station "Avenue N" ⟨-73.926913, 40.618915⟩,
  station "Kings Plaza–Avenue U" ⟨-73.922482, 40.609842⟩]

def crayon : Crayon := {
  dir := "crayons/utica-avenue"
  output := "utica_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.5   -- express tracks 3 and 4 at the tie, as mapped
  origin := ⟨-73.9342001, 40.6689550⟩   -- the start tie node
  view := "13.3/40.639/-73.929"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end UticaAvenue
