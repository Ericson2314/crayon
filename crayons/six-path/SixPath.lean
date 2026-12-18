import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 6 to
PATH, 0.5 km. From the south end of Brooklyn Bridge–City Hall, where the 6's local tracks
go on into the City Hall loop, two new tracks turn west under Barclay Street and come round
south into PATH's World Trade Center station, and the 6 takes over PATH's Newark–World
Trade Center service through it.

Laid out by hand: off the locals' curve at the station's south end, a curve onto the line of
Barclay Street, and the last straight and curve solved by the fit onto the PATH station's
tracks.

Choices made without asking: the line leaves at the loop's start rather than from the loop
(the loop stays for turning trains short); it enters the PATH station from the north, by the
platform tracks' north ends; curves of 150 and 100 m, as tight as the loop's. The mapped PATH
tracks there are a tangle of short ways; the second track's tie is only reported. -/
namespace SixPath
open Crayon

def line : Alignment := {
  heading := some 223   -- south-west off the end of the station
  tracks := 2
  ties := {
    start := [
      (1, { way := 817018809, node := some ⟨-74.0044446, 40.7128632⟩ }),   -- the reference: local track 1, at the station's south end
      (2, { way := 813742873, reportOnly := true })]                      -- local track 4 beside it
    «end» := [
      (1, { way := 802613139, node := some ⟨-74.0127036, 40.7111125⟩ }),   -- onto a World Trade Center platform track
      (2, { way := 802613143, reportOnly := true })]                      -- and the one beside it
  }
  elements := [
    .tangent 25,
    .curve (-150) 40 145.9,     -- right, west under Barclay Street
    .tangent .fit,              -- under Barclay Street (fit: length so the curve lands on PATH)
    .curve 100 40 .fit,         -- left, south into the World Trade Center (fit: arc from the bearings)
    .tangent .fit]              -- onto its tracks (fit: length to the tie)
}

def crayon : Crayon := {
  dir := "crayons/six-path"
  output := "six_path.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  trackSpacing := 3.9
  origin := ⟨-74.0044446, 40.7128632⟩   -- the start tie node
  view := "16/40.7125/-74.0085"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end SixPath
