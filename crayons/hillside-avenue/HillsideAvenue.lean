import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), fourth decade: the Hillside Avenue extension,
the F from Jamaica–179th Street east under Hillside Avenue through Hollis and Holliswood to
Springfield Boulevard in Queens Village.

It carries on from the end of the tail tracks east of 179th Street, in tunnel, and runs under
Hillside Avenue to a terminal at Springfield Boulevard. Laid out by `crayon plan` along a
guide of straights through the plan's four stations (within 2 m of them), which keeps the
platforms off the curves; the plan's own line follows the avenue's bends and strays up to 20 m
from this one, still under the avenue.

Choices made without asking: the extension continues the lower level's middle pair of tail
tracks (7 and 8), the line's middle; side platforms of 183 m (600 ft), as the IND's; 150 m of
tail track past Springfield Boulevard. -/
namespace HillsideAvenue
open Crayon

def line : Alignment := {
  heading := some 72   -- east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 818900547, node := some ⟨-73.7781719, 40.7139906⟩ }),   -- the reference: tail track 8, its end
      (2, { way := 818900548, reportOnly := true })]                       -- tail track 7 beside it (mapped converging)
  }
  elements := [
    .tangent 570.958,            -- 188th Street
    .curve 1000 60 211.255,      -- left, with Hillside Avenue
    .tangent 1013.080,           -- Francis Lewis Boulevard
    .curve 800 60 137.486,       -- left
    .tangent 116.017,
    .curve (-800) 60 95.110,     -- right, onto the avenue's line past 212th Street
    .tangent 1090.086]           -- 214th Street, Springfield Boulevard, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "188th Street–Hollis" ⟨-73.773585, 40.715116⟩,
  station "Francis Lewis Boulevard–Holliswood" ⟨-73.759221, 40.721233⟩,
  station "214th Street" ⟨-73.751698, 40.726003⟩,
  station "Springfield Boulevard–Queens Village" ⟨-73.743959, 40.730273⟩]

def crayon : Crayon := {
  dir := "crayons/hillside-avenue"
  output := "hillside_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.7
  origin := ⟨-73.7781719, 40.7139906⟩   -- the start tie node
  view := "14/40.722/-73.761"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end HillsideAvenue
