import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), second decade: the Flushing Line Extension,
the 7 train on east from Flushing–Main Street under Roosevelt Avenue and on to 162nd Street
by Northern Boulevard, with stations at 149th Street and 162nd Street.

It carries the 7's two outer tail tracks east of Main Street (tracks 1 and 2) straight on
through their bumpers, under Roosevelt Avenue to 149th Street, then bends right along the
plan's line to a terminal at 162nd Street. Laid out by `crayon plan` along the plan's line
(within 15 m of it); the stations are the plan's.

Choices made without asking: side platforms of 172 m (an 11-car train of 51-ft cars, the
7's); the tracks keep the tail tracks' spacing (12.7 m, the middle tail track between them
ends at its bumper as now); 162nd Street is set about 110 m east of the plan's point, so its
platforms stand on the straight past the last curve, with 120 m of tail track beyond. -/
namespace FlushingExtension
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
    .tangent 1317.527,          -- under Roosevelt Avenue: 149th Street
    .curve (-700) 60 210.203,   -- right
    .tangent 6.058,
    .curve (-800) 60 223.759,   -- right, onto the plan's line by Northern Boulevard
    .tangent 94.627,
    .curve (-500) 40 86.610,    -- right, towards 162nd Street
    .tangent 334.847]           -- 162nd Street, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 172, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "149th Street" ⟨-73.816414, 40.763131⟩,
  station "162nd Street" ⟨-73.80248, 40.76134⟩]

def crayon : Crayon := {
  dir := "crayons/flushing-extension"
  output := "flushing_extension.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 12.71   -- tail tracks 1 and 2 at the tie, as mapped
  origin := ⟨-73.8290629, 40.759782⟩   -- the start tie node
  view := "14.6/40.762/-73.816"
  level := .tunnel
  -- the bumpers of tail tracks 1 and 2, which the tracks now run through
  replaced := fun _ _ _ => [821671634, 821671636]
}

end FlushingExtension
