import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), second decade: the BMT Astoria Line
extended to LaGuardia Airport, the N and W on from Astoria–Ditmars Boulevard along 19th Avenue
to the airport's terminals, with stations at 19th Avenue–Steinway Street, Hazen Street, LGA
Terminal A, Terminal B and Terminal C.

The plan draws two variants: "Astoria Line Extension to LGA (19th Ave)", with all five
stations, and "BMT Astoria Line Extension", a more direct line along Ditmars Boulevard with
only the Terminal B and C stations on it. This is the first, the one the plan's stations sit
on. It carries Ditmars Boulevard's two tracks straight on past their ends, north-east over
31st Street, turns right onto 19th Avenue, runs south-east along it (19th Avenue–Steinway
Street, Hazen Street) and on the same straight to Terminal A at the airport's west end, then
turns left along the terminal frontage to Terminal B and right to a terminal at Terminal C.
Laid out from tangent points on the plan's line: the plan's line wiggles along streets and
roadways the straights here cut across (it strays up to about 100 m from the straights, at
the loop south of Terminal A); the stations are the plan's.

Choices made without asking: elevated all the way, as the Astoria Line is; the tracks keep
Ditmars Boulevard's spacing (7.8 m) with island platforms of 183 m (the N and W's, 600 ft) as
there; curves of 250 m; Terminal B set about 90 m west of the plan's point, so it stands
clear of the curve after it; the direct Ditmars Boulevard variant not drawn. -/
namespace AstoriaLaGuardia
open Crayon

def line : Alignment := {
  heading := some 43   -- north-east, along the Astoria Line
  tracks := 2
  ties := {
    start := [
      (2, { way := 813459275, node := some ⟨-73.9113153, 40.7756906⟩ }),   -- the reference: track 1, at its end past Ditmars Boulevard
      (1, { way := 813532951 })]                                             -- track 2 beside it (7.8 m), which ends 0.3 m further on
  }
  elements := [
    .tangent 615.296,           -- over 31st Street
    .curve (-250) 40 351.967,   -- right, onto 19th Avenue
    .tangent 1839.009,          -- along 19th Avenue: Steinway Street, Hazen Street; Terminal A
    .curve 250 40 269.448,      -- left, along the terminals
    .tangent 710.063,           -- Terminal B
    .curve (-250) 40 192.646,   -- right, towards Terminal C
    .tangent 630.037]           -- Terminal C, and the tail tracks
}

/-- an island platform, between the tracks as at Ditmars Boulevard -/
def island : List Platform := [{ ref := "A", between := some (1, 2), width := 4.6 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := island, edgeGap := 1.6 }

def stations : List Station := [
  station "19th Avenue–Steinway Street" ⟨-73.899425, 40.778244⟩,
  station "Hazen Street" ⟨-73.893077, 40.773876⟩,
  station "LGA Terminal A" ⟨-73.888984, 40.770925⟩,
  station "Terminal B" ⟨-73.8758, 40.7709⟩,
  station "Terminal C" ⟨-73.866256, 40.769618⟩]

def crayon : Crayon := {
  dir := "crayons/astoria-laguardia"
  output := "astoria_laguardia.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.80   -- Astoria Line tracks 1 and 2 at the tie, as mapped
  origin := ⟨-73.9113153, 40.7756906⟩   -- the start tie node
  view := "13.8/40.774/-73.890"
  level := .bridge
  replaced := fun _ _ _ => []
}

end AstoriaLaGuardia
