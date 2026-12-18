import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), fourth decade: the Cross Bronx Express, a new
east–west subway across the north Bronx, from Broadway at Marble Hill (the 1 at 225th Street,
Metro-North's Marble Hill) to Co-op City South–Erskine Place on the Northeast Corridor.

A new line, tied to no existing track at either end: it starts with tail tracks west of
Broadway and ends with tail tracks past Co-op City South. In tunnel throughout: from Broadway
south-east to Sedgwick Avenue, under Fordham Road past Jerome Avenue (the 4) and the Grand
Concourse (the B and D), down Fordham Road to Fordham Plaza (Metro-North's Fordham), east past
the Bronx Zoo to Southern Boulevard, along Pelham Parkway (the 2 at White Plains Road, the 5
at Williamsbridge Road) to Eastchester Road, and north-east beside the Northeast Corridor to
Co-op City South, the station of Metro-North's Penn Station Access there.

Laid out by `crayon plan` along a guide of straights through the plan's stations. The plan's
line follows the streets' bends; this one keeps to straights between the stations and strays
up to 50 m from it (under Pelham Parkway's wide median, where Neill Avenue's station is 50 m
south of the plan's point). The plan has no station on the curves, but Fordham Road's jog
between the Grand Concourse and Fordham Plaza is too short for straights through both, so
Grand Concourse and Fordham Road–Third Avenue are moved 40 m and 30 m along the line from the
plan's points, and their platforms, and Southern Boulevard's, end on the spirals of the curves
either side (R 250 and 300 m).

Choices made without asking: tunnel throughout (the plan does not say, and the line crosses
under four elevated and open-cut lines); side platforms of 183 m (600 ft); 150 m of tail track
at both ends; no track connection to the Pelham Line extension (`pelham-extension`), whose
Erskine Place is 170 m north-east of Co-op City South and is the transfer to it; no stop area
grouping with the transfer stations on the existing lines. -/
namespace CrossBronxExpress
open Crayon

def line : Alignment := {
  start := some ⟨-73.91124788524212, 40.875122022745245⟩   -- the tail tracks' end, north-west of Broadway
  bearing := 145
  tracks := 2
  elements := [
    .tangent 521.859,           -- Broadway
    .curve 300 40 143.258,      -- left, east towards Sedgwick Avenue
    .tangent 411.593,           -- Sedgwick Avenue
    .curve (-800) 60 83.385,    -- right, onto Fordham Road
    .tangent 429.765,           -- Jerome Avenue, Grand Concourse
    .curve (-250) 40 202.156,   -- right, down Fordham Road
    .tangent 68.840,
    .curve 250 40 208.255,      -- left, at Fordham Plaza
    .tangent 1004.584,          -- Fordham Road–Third Avenue, Southern Boulevard
    .curve 300 40 119.529,      -- left, onto Pelham Parkway
    .tangent 3657.831,          -- White Plains Road, Williamsbridge Road, Neill Avenue, Eastchester Road
    .curve 800 60 238.861,      -- left, beside the Northeast Corridor
    .tangent 368.825]           -- Co-op City South, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Broadway" ⟨-73.910226, 40.874017⟩,
  station "Sedgwick Avenue" ⟨-73.903824, 40.869587⟩,
  station "Jerome Avenue" ⟨-73.897701, 40.867537⟩,
  station "Grand Concourse" ⟨-73.894776, 40.866249⟩,                -- 40 m west of the plan's point
  station "Fordham Road–Third Avenue" ⟨-73.889955, 40.860960⟩,      -- 30 m east of the plan's point
  station "Southern Boulevard" ⟨-73.881319, 40.857432⟩,             -- 50 m west of the plan's point
  station "White Plains Road" ⟨-73.867453, 40.856825⟩,
  station "Williamsbridge Road" ⟨-73.856815, 40.857065⟩,
  station "Neill Avenue" ⟨-73.849337, 40.857665⟩,
  station "Eastchester Road" ⟨-73.844005, 40.857320⟩,
  station "Co-op City South–Erskine Place" ⟨-73.828254, 40.858964⟩]

def crayon : Crayon := {
  dir := "crayons/cross-bronx-express"
  output := "cross_bronx_express.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.7
  origin := ⟨-73.91124788524212, 40.875122022745245⟩   -- the start
  view := "13.2/40.863/-73.870"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end CrossBronxExpress
