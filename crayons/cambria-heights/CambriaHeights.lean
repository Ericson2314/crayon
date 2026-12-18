import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): "Cambria
Heights: 6.6 km, $1.3 billion", the Archer Avenue line's lower level (the E) on from Jamaica
Center east and down Merrick Boulevard, then east along Linden Boulevard through St. Albans to
Cambria Heights.

The plan's map names no new stations; they are named here after the streets by its dots:
Merrick Boulevard (at Liberty Avenue), 109th Avenue, Linden Boulevard (at Merrick Boulevard),
St. Albans (the LIRR's), 197th Street, Francis Lewis Boulevard and Cambria Heights–229th
Street.

It carries the lower level's two tail tracks east of Jamaica Center straight on from where
they now curve south (the curve `southeast-queens` follows, for another plan), under Liberty
Avenue to Merrick Boulevard, down Merrick Boulevard, left onto Linden Boulevard and under it to
a terminal at 229th Street. Laid out by `crayon plan` on a guide of straights through the
plan's points.

Choices made without asking: in tunnel throughout (the plan does not say otherwise); the tail
tracks' curve south is in `replaced`; the tracks keep the tail tracks' spacing (11.0 m, as
mapped); side platforms of 183 m (600 ft); Merrick Boulevard 220 m west of the plan's point
and Linden Boulevard 330 m north of it, off the curves at the corners of Merrick Boulevard;
Francis Lewis Boulevard 330 m east of the plan's point, off the curve where Linden Boulevard
bends there; 150 m of tail track past 229th Street. -/
namespace CambriaHeights
open Crayon

def line : Alignment := {
  heading := some 72   -- east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 824332529, node := some ⟨-73.8002468, 40.7023363⟩ }),   -- the reference: tail track 2A, where its curve south begins
      (2, { way := 803030164, reportOnly := true })]                         -- tail track 1A beside it (mapped not quite parallel)
  }
  elements := [
    .tangent 36.057,
    .curve (-250) 40 36.586,    -- right, under Liberty Avenue
    .tangent 531.315,           -- Merrick Boulevard
    .curve (-250) 40 190.438,   -- right, down Merrick Boulevard
    .tangent 1247.626,          -- 109th Avenue, Linden Boulevard
    .curve 300 40 236.353,      -- left, onto Linden Boulevard
    .tangent 1193.525,          -- St. Albans
    .curve 400 40 96.811,       -- left, with Linden Boulevard
    .tangent 1264.346,          -- 197th Street
    .curve (-400) 40 253.280,   -- right, with Linden Boulevard
    .tangent 1253.4]            -- Francis Lewis Boulevard, Cambria Heights, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Merrick Boulevard" ⟨-73.7940, 40.7025⟩,
  station "109th Avenue" ⟨-73.7853, 40.6972⟩,
  station "Linden Boulevard" ⟨-73.7816, 40.6938⟩,
  station "St. Albans" ⟨-73.7665, 40.6916⟩,
  station "197th Street" ⟨-73.7547, 40.6935⟩,
  station "Francis Lewis Boulevard" ⟨-73.7410, 40.6953⟩,
  station "Cambria Heights–229th Street" ⟨-73.7319, 40.6925⟩]

def crayon : Crayon := {
  dir := "crayons/cambria-heights"
  output := "cambria_heights.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 10.97   -- tail tracks 2A and 1A at the tie, as mapped
  origin := ⟨-73.8002468, 40.7023363⟩   -- the start tie node
  view := "13.6/40.696/-73.765"
  level := .tunnel
  -- the tail tracks' curve south, which the line leaves
  replaced := fun _ _ _ => [803030161, 803030165]
}

end CambriaHeights
