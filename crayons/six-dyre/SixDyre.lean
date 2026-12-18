import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 6 to Co-op
City, on from Pelham Bay Park north beside the Hutchinson River Parkway and the New England
Thruway, through Co-op City along the Hutchinson River, to Eastchester–Dyre Avenue on the 5.
4.7 km on the map (3.7 km elevated), $600 million.

It starts as `pelham-extension` (A Better Billion's plan) does, on the tail tracks past Pelham
Bay Park, on the line's viaduct, and turns north beside the parkway to Erskine Place, over the
Northeast Corridor; then, where that plan goes on to Bartow Avenue by the Thruway, this one
turns north-north-east to Bartow Avenue at Co-op City Boulevard and runs straight up the
boulevard along the east side of Co-op City, then goes down into tunnel and turns north-west
under the north end of Co-op City and Boston Road to a terminal beside Dyre Avenue. Laid out
by `crayon plan` along the map's line (within about 40 m of it).

The map does not name the new stations; the names here are the streets at its dots: Erskine
Place, Bartow Avenue–Bay Plaza, Co-op City Boulevard, Peartree Avenue, Eastchester–Dyre
Avenue.

Choices made without asking: the map has two stops 400 m apart at Bay Plaza and Asch Loop,
with a hook between them; one station on Bartow Avenue takes both; and a stop at Boston Road
350 m short of Dyre Avenue, which the terminal takes; elevated to Peartree Avenue, then in
tunnel (the map's 1 km underground); the tracks keep the tail tracks' spacing (7.9 m); side
platforms of 157 m (515 ft, the IRT's length); 60 m of tail track past the terminal. -/
namespace SixDyre
open Crayon

def line : Alignment := {
  heading := some 59   -- north-east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (2, { way := 764882361, node := some ⟨-73.8287369, 40.8522255⟩ }),   -- the reference: tail track 2, its middle node
      (1, { way := 813520867 })]                                           -- tail track 3 beside it
  }
  elements := [
    .tangent 135.134,           -- along the tail tracks
    .curve 250 40 188.567,      -- left, north beside the Hutchinson River Parkway
    .tangent 111.611,
    .curve 400 40 107.792,      -- left, north-west
    .tangent 836.515,           -- over the Northeast Corridor: Erskine Place
    .curve (-300) 40 101.609,   -- right, onto Co-op City Boulevard
    .tangent 1674.669,          -- Bartow Avenue, Co-op City Boulevard, Peartree Avenue
    .curve 250 40 179.335,      -- left, north-west, in tunnel
    .tangent 809.612]           -- under Boston Road to Dyre Avenue, and the tail tracks
  levels := [(⟨-73.8238, 40.8812⟩, .tunnel)]   -- the portal north of Peartree Avenue
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Erskine Place" ⟨-73.826628, 40.859820⟩,
  station "Bartow Avenue–Bay Plaza" ⟨-73.8272, 40.8693⟩,
  station "Co-op City Boulevard" ⟨-73.82529, 40.8751⟩,
  station "Peartree Avenue" ⟨-73.82369, 40.8800⟩,
  station "Eastchester–Dyre Avenue" ⟨-73.8291, 40.8875⟩]

def crayon : Crayon := {
  dir := "crayons/six-dyre"
  output := "six_dyre.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.9   -- tail tracks 2 and 3 at the tie, as mapped
  origin := ⟨-73.8287369, 40.8522255⟩   -- the start tie node
  view := "14/40.870/-73.827"
  level := .bridge
  replaced := fun _ _ _ => []
}

end SixDyre
