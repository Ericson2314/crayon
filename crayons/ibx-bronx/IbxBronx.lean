import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the IBX on
beyond Jackson Heights, north up the freight corridor to Astoria, over the Hell Gate Bridge and
Randalls Island into the Bronx, through Port Morris and Mott Haven to Melrose and 161st Street.

It continues `ibx` (the MTA's IBX, in the plan), which is itself a proposal, so it starts free
where that crayon ends, on its bearing, north of Roosevelt Avenue. (`ibx-astoria`, A Better
Billion's extension, leaves the corridor for 31st Street; this one stays on it.) Laid out by
`crayon plan` along the freight track: the CSX Fremont Secondary up to where Amtrak's Hell Gate
line joins it from the south-west north of 31st Avenue, then the freight track on the Hell
Gate line's viaduct, over the Hell Gate Bridge, across Randalls Island and the Bronx Kill and
down into Port Morris; within 11 m of it. There it turns back sharply north-west (60 m, as
light rail can) onto the abandoned Port Morris Connection, the old New York Central freight
branch, in its cut and tunnel north past St. Mary's Park and under Mott Haven to Melrose, and
then in tunnel west under the blocks north of 161st Street to Grand Concourse.

The Hell Gate Bridge was built for four tracks and carries three: Amtrak's two and the freight
track, on the east side. The IBX runs on the freight track's line, its two tracks either side of
it (one in the empty fourth track's place), from Astoria into the Bronx; freight trains share its
tracks (at night, as on New Jersey's River Line), since the corridor has no room for a fifth
and sixth track on the bridge and its approach viaducts.

The map does not name the new stations; the names here are the streets at its dots: Northern
Boulevard, 31st Avenue, Astoria Boulevard, Ditmars Boulevard (by the N and W's Astoria–Ditmars
Boulevard), East 143rd Street–St. Mary's Street (the 6), 149th Street–Westchester Avenue (the
2 and 5's 3rd Avenue–149th Street is 400 m west), Melrose (Metro-North), 161st Street–Grand
Concourse (the B and D, the 4).

Choices made without asking: the alignment above; the map's dot by 65th Street on the R is
taken for the R's station, not an IBX stop; its stop at 3rd Avenue–149th Street moves onto the
Port Morris Connection, 200 m north of 149th Street; the terminal is 150 m north of 161st
Street, where the line from Melrose meets Grand Concourse; the IBX's 120 m side platforms and
4 m track spacing; the line at the corridor's level (surface) to Northern Boulevard, on the
viaducts and bridge from north of 31st Avenue to Port Morris, then in tunnel. -/
namespace IbxBronx
open Crayon

def line : Alignment := {
  bufferAtStart := some false   -- carries on from the IBX
  start := some ⟨-73.89486646, 40.74707693⟩   -- where `ibx` ends, north of Roosevelt Avenue
  bearing := 335.4                              -- `ibx`'s end bearing
  tracks := 2
  elements := [
    .tangent 347.750,
    .curve 3000 60 24.746,   -- left 1.6°
    .tangent 365.372,
    .curve (-3000) 60 2.793,   -- right 1.2°
    .tangent 2063.785,
    .curve 1000 60 66.201,   -- left 7.2°
    .tangent 252.318,
    .curve 600 60 67.814,   -- left 12.2°
    .tangent 1048.059,
    .curve (-1200) 60 3.770,   -- right 3.0°
    .tangent 3.749,
    .curve (-300) 40 36.564,   -- right 14.6°
    .tangent 80.192,
    .curve (-220) 40 31.092,   -- right 18.5°
    .tangent 16.817,
    .curve (-300) 40 17.352,   -- right 11.0°
    .tangent 3.324,
    .curve (-350) 40 26.913,   -- right 11.0°
    .tangent 3.378,
    .curve (-220) 40 20.797,   -- right 15.8°
    .tangent 8.013,
    .curve (-2000) 60 161.788,   -- right 6.4°
    .tangent 397.748,
    .curve (-1000) 60 70.691,   -- right 7.5°
    .tangent 17.616,
    .curve (-1500) 60 64.983,   -- right 4.8°
    .tangent 180.002,
    .curve 3000 60 525.535,   -- left 11.2°
    .tangent 503.286,
    .curve 60 40 48.375,   -- left 84.4°
    .tangent 308.614,
    .curve (-250) 40 90.916,   -- right 30.0°
    .tangent 507.393,
    .curve (-250) 40 46.432,   -- right 19.8°
    .tangent 11.617,
    .curve (-500) 40 48.102,   -- right 10.1°
    .tangent 577.578,
    .curve 220 40 13.574,   -- left 14.0°
    .tangent 2.250,
    .curve 180 40 10.050,   -- left 15.9°
    .tangent 5.294,
    .curve 250 40 207.146,   -- left 56.6°
    .tangent 779.540]
  levels := [
    (⟨-73.9045, 40.7625⟩, .bridge),     -- onto the Hell Gate line's viaduct, where Amtrak joins
    (⟨-73.9093, 40.8035⟩, .surface),    -- down in Port Morris
    (⟨-73.9085, 40.8076⟩, .tunnel)]     -- the Port Morris Connection's cut and tunnel, and on under Melrose
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 120, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Northern Boulevard" ⟨-73.8986, 40.7530⟩,
  station "31st Avenue" ⟨-73.9040, 40.7618⟩,
  station "Astoria Boulevard" ⟨-73.9088, 40.7695⟩,
  station "Ditmars Boulevard" ⟨-73.9121, 40.7743⟩,
  station "East 143rd Street–St. Mary's Street" ⟨-73.9085, 40.8080⟩,
  station "149th Street–Westchester Avenue" ⟨-73.9125, 40.8180⟩,
  station "Melrose" ⟨-73.9150, 40.8257⟩,
  station "161st Street–Grand Concourse" ⟨-73.9205, 40.8269⟩]

def crayon : Crayon := {
  dir := "crayons/ibx-bronx"
  output := "ibx_bronx.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.0
  origin := ⟨-73.89486646, 40.74707693⟩   -- the start
  view := "12.8/40.788/-73.912"
  level := .surface
  replaced := fun _ _ _ => []
}

end IbxBronx
