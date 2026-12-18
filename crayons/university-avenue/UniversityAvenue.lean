import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the University
Avenue line, a branch of the 4 off the Jerome Avenue Line north of 161st Street, under Ogden
Avenue and University Avenue to Fordham Road, then north to Kingsbridge Road and west to a
terminal at Marble Hill–225th Street (the 1, Metro-North's Hudson Line). 5.7 km on the map,
$1.2 billion.

It leaves the Jerome Avenue el's outer tracks (1 and 4, the express track between) between
161st and 167th Streets, where the el is straight over River Avenue, curving off to the west
and down a ramp into tunnel; the northbound track crosses over the southbound one and the
express track on the way off, a flying junction. Then north-north-west under the blocks to
Ogden Avenue, under it and University Avenue (one straight from Washington Bridge to
Tremont Avenue, another past Burnside Avenue), and off University Avenue near Fordham Road on
a straight north under Sedgwick Avenue, as the map's line runs, to Kingsbridge Road; then
round to the west under 225th Street to the terminal east of Broadway. Laid out by `crayon
plan` through tangent points chosen to keep the platforms on straights, within about 30 m of
the streets.

The map does not name the new stations; the names here are the streets at its dots:
167th Street–Ogden Avenue, 174th Street–Washington Bridge, Tremont Avenue, Burnside Avenue,
Fordham Road, Kingsbridge Road, Marble Hill–225th Street.

Choices made without asking: the map has a stop at about 170th Street and another 350 m on
at Washington Bridge; one station takes both, at 174th Street; the junction is drawn as two
tracks curving off together (the flyover is not a separate piece); side platforms of 157 m
(515 ft, the IRT's length); 90 m of tail track past the terminal. -/
namespace UniversityAvenue
open Crayon

def line : Alignment := {
  heading := some 24   -- north, along the el
  tracks := 2
  ties := {
    start := [
      (2, { way := 813514630, node := some ⟨-73.9254212, 40.8287836⟩ }),   -- the reference: Jerome Avenue el track 1 (the west one), a node mid-straight over River Avenue
      (1, { way := 813514631 })]                                           -- track 4 beside it, the express track between
  }
  elements := [
    .tangent 48.650,              -- along the el
    .curve 200 40 125.693,        -- left, off the el and down the ramp
    .tangent 421.159,             -- under the blocks to Ogden Avenue
    .curve (-300) 40 192.136,     -- right, onto Ogden Avenue
    .tangent 827.962,             -- under Ogden Avenue: 167th Street
    .curve (-300) 40 85.380,      -- right, onto University Avenue
    .tangent 919.680,             -- Washington Bridge, Tremont Avenue
    .curve 600 60 86.295,         -- left
    .tangent 1035.938,            -- Burnside Avenue
    .curve 400 40 130.684,        -- left, off University Avenue, north
    .tangent 1194.921,            -- Fordham Road, Kingsbridge Road
    .curve 160 40 229.499,        -- left, west under 225th Street
    .tangent 330.790]             -- Marble Hill, and the tail tracks
  levels := [(⟨-73.92545, 40.83150⟩, .tunnel)]   -- the portal at the foot of the ramp
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "167th Street–Ogden Avenue" ⟨-73.92665, 40.8380⟩,
  station "174th Street–Washington Bridge" ⟨-73.92109, 40.8462⟩,
  station "Tremont Avenue" ⟨-73.9166, 40.8496⟩,
  station "Burnside Avenue" ⟨-73.9114, 40.8549⟩,
  station "Fordham Road" ⟨-73.9062, 40.8630⟩,
  station "Kingsbridge Road" ⟨-73.90539, 40.8684⟩,
  station "Marble Hill–225th Street" ⟨-73.9080, 40.8745⟩]

def crayon : Crayon := {
  dir := "crayons/university-avenue"
  output := "university_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.1   -- el tracks 1 and 4 at the tie, as mapped
  origin := ⟨-73.9254212, 40.8287836⟩   -- the start tie node
  view := "13.6/40.852/-73.915"
  level := .bridge
  replaced := fun _ _ _ => []
}

end UniversityAvenue
