import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): "7 to
Whitestone: 5.5 km (1 km trench), $1 billion", the 7 train on from Flushing–Main Street north
through Flushing and College Point to Whitestone.

The plan's map names no new stations; they are named here after the streets by its dots:
Northern Boulevard (shared with the Northern Boulevard–50th Street line,
`northern-boulevard-50th`), 32nd Avenue (by Linden Place), 25th Avenue, 20th Avenue, 14th
Avenue–138th Street, 145th Street (by the Whitestone Expressway) and Whitestone–154th Street,
by the Cross Island Parkway.

It carries on from the 7's two outer tail tracks east of Main Street (the ties `flushing-
extension` takes straight on, for another plan), turns left under Union Street and runs north
on one straight under Flushing, through the old Flushing Airport in a trench, to 20th Avenue,
then turns right onto 14th Avenue and runs east under it to a terminal at 154th Street. Laid
out by `crayon plan` on a guide of two straights through the stations.

Choices made without asking: the plan's line wanders with the streets (up Linden Place and
College Point Boulevard, curving east between 20th and 14th Avenues); two straights stand in
for it, up to about 100 m east of it in Flushing and 200 m west of it at the corner by 20th
Avenue; Northern Boulevard is 100 m east of Main Street, so the turn off the tail tracks fits
(R 150); the trench, which the plan does not place, is the kilometre through the old airport;
the tracks keep the tail tracks' spacing (12.7 m); side platforms of 172 m (an 11-car 7
train); 150 m of tail track past Whitestone. -/
namespace SevenWhitestone
open Crayon

def line : Alignment := {
  heading := some 72   -- east-north-east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 819288488, node := some ⟨-73.8290629, 40.759782⟩ }),   -- the reference: tail track 2, at its bumper
      (2, { way := 819288489 })]                                           -- tail track 1 beside it (12.7 m)
  }
  elements := [
    .tangent 28.392,
    .curve 150 40 199.467,      -- left, north under Union Street
    .tangent 2528.024,          -- Northern Boulevard, 32nd Avenue, 25th Avenue, 20th Avenue
    .curve (-250) 40 402.776,   -- right, onto 14th Avenue
    .tangent 2499.973]          -- 14th Avenue–138th Street, 145th Street, Whitestone, and the tail tracks
  levels := [
    (⟨-73.8323, 40.7710⟩, .surface),   -- into the trench, through the old airport
    (⟨-73.8358, 40.7800⟩, .tunnel)]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 172, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  { station "Northern Boulevard" ⟨-73.8285, 40.7640⟩ with
    groupedWith := [⟨-73.8292, 40.7640⟩] },   -- the Northern Boulevard–50th Street line's
  station "32nd Avenue" ⟨-73.8308, 40.7688⟩,
  station "25th Avenue" ⟨-73.8342, 40.7760⟩,
  station "20th Avenue" ⟨-73.8368, 40.7815⟩,
  station "14th Avenue–138th Street" ⟨-73.8300, 40.7870⟩,
  station "145th Street" ⟨-73.8220, 40.7879⟩,
  station "Whitestone–154th Street" ⟨-73.8095, 40.7893⟩]

def crayon : Crayon := {
  dir := "crayons/seven-whitestone"
  output := "seven_whitestone.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 12.71   -- tail tracks 1 and 2 at the tie, as mapped
  origin := ⟨-73.8290629, 40.759782⟩   -- the start tie node
  view := "14/40.775/-73.828"
  level := .tunnel
  -- the bumpers of tail tracks 1 and 2, which the tracks now run through
  replaced := fun _ _ _ => [821671634, 821671636]
}

end SevenWhitestone
