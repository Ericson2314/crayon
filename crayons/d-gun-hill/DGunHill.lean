import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the D to Gun
Hill Road, on from Norwood–205th Street east to the 2 and 5 at Gun Hill Road on the White
Plains Road Line, with one stop between at Webster Avenue by Metro-North's Harlem Line. 1.4 km
on the map, $300 million.

It carries on from the ends of the D's tail tracks east of Norwood–205th Street, under 205th
Street, curves left at Webster Avenue and runs straight north-east under the blocks, beneath
the Bronx River Parkway and the Harlem Line, to a terminal under the south end of the White
Plains Road el's Gun Hill Road station. Laid out by `crayon plan`.

The map does not name the new stations: Webster Avenue (its dot is at Gun Hill Road and the
Harlem Line's Williams Bridge station) and Gun Hill Road.

Choices made without asking: the map's line hooks north up Webster Avenue to Gun Hill Road and
then east along it; a subway's curves cannot make that hook in the 650 m from the tail tracks
with platforms on straights, so the line goes straight from the tail tracks to Gun Hill Road,
and the Webster Avenue stop is about 500 m south of Williams Bridge, at 208th–210th Streets;
in tunnel all the way; side platforms of 183 m (600 ft, the IND's length); 60 m of tail track
past the terminal. -/
namespace DGunHill
open Crayon

def line : Alignment := {
  heading := some 122   -- east-south-east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (2, { way := 796650853, node := some ⟨-73.8749089, 40.8729997⟩ }),   -- the reference: tail track 1 (the north one), its end
      (1, { way := 796650851, reportOnly := true })]                       -- tail track 2 beside it (it ends 1.7 m short of track 1)
  }
  elements := [
    .tangent 20.896,           -- on along the tail tracks
    .curve 150 40 160.709,     -- left, at Webster Avenue
    .tangent 715.511]          -- Webster Avenue, Gun Hill Road, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Webster Avenue" ⟨-73.87122, 40.87377⟩,
  station "Gun Hill Road" ⟨-73.8675, 40.8763⟩]

def crayon : Crayon := {
  dir := "crayons/d-gun-hill"
  output := "d_gun_hill.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 9.7  -- the tail tracks at the tie, as mapped
  origin := ⟨-73.8749089, 40.8729997⟩   -- the start tie node
  view := "15.4/40.875/-73.871"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end DGunHill
