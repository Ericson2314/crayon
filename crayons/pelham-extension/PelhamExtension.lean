import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), third decade: the Pelham Line extension, the
6 train from Pelham Bay Park north to Co-op City, with stations at Erskine Place (by the Co-op
City station of Metro-North's Penn Station Access, where the Northeast Corridor passes) and
Bartow Avenue.

It carries on along the tail tracks past Pelham Bay Park, on the line's viaduct, turns north
beside the Hutchinson River Parkway, crosses the Northeast Corridor at Erskine Place and runs
north-west through Co-op City to a terminal at Bartow Avenue. Laid out by `crayon plan`
along a guide of straights through the plan's two stations: the turn north is taken a little
later and wider than the plan's line (up to 30 m east of it), so that Erskine Place's
platforms are off the curve.

Choices made without asking: elevated all the way, as the line is at Pelham Bay Park (the
ground is the parkway's edge and Co-op City's filled marsh); the tracks keep the tail tracks'
spacing (7.9 m, the island platform's at Pelham Bay Park); side platforms of 157 m (515 ft),
the IRT's length; 150 m of tail track past Bartow Avenue. The Cross Bronx Express's Co-op City
South–Erskine Place, 170 m south-west of Erskine Place by the Northeast Corridor, is the
transfer to it (`cross-bronx-express`). -/
namespace PelhamExtension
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
    .tangent 166.802,           -- along the tail tracks
    .curve 250 40 219.641,      -- left, north beside the Hutchinson River Parkway
    .tangent 197.431,
    .curve 400 40 142.974,      -- left, north-west towards Co-op City
    .tangent 925.630,           -- over the Northeast Corridor: Erskine Place
    .curve (-1000) 60 40.465,   -- right
    .tangent 270.367]           -- Bartow Avenue, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Erskine Place" ⟨-73.826628, 40.859820⟩,
  station "Bartow Avenue" ⟨-73.832223, 40.868640⟩]

def crayon : Crayon := {
  dir := "crayons/pelham-extension"
  output := "pelham_extension.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.9   -- tail tracks 2 and 3 at the tie, as mapped
  origin := ⟨-73.8287369, 40.8522255⟩   -- the start tie node
  view := "14.6/40.860/-73.828"
  level := .bridge
  replaced := fun _ _ _ => []
}

end PelhamExtension
