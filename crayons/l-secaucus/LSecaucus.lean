import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the L to
Secaucus. From the L's tail tracks west of 8th Avenue the line carries on west under 14th
Street, turns north at the river under the line of 11th Avenue, turns west under the Hudson
to north Hoboken (14th Street
by Park Avenue), runs straight west-north-west through the Palisades under Union City
(Palisade Avenue, Summit Avenue), comes out at Tonnelle Avenue and crosses the Meadowlands
elevated to a terminal at Secaucus Junction.

Laid out by `crayon plan` along a line drawn from the plan's map; the stations are its dots.

Choices made without asking: the stations' names (the map does not label new stations);
side platforms of 183 m (an 8-car L is 146 m; room to lengthen); no station at 24th Street,
where the plan has one shared with the 7 (the two lines meet there going opposite ways, so it
would need them on separate levels crossing in the station: too hard for what it gives; their
tunnels cross twice, by the Manhattan shore and under north Hoboken, one beneath the other,
never at grade and on no shared track); the portal
just east of Tonnelle Avenue, so Tonnelle Avenue and Secaucus Junction are elevated; the
terminal east of Secaucus Junction's upper level, beside the Northeast Corridor. -/
namespace LSecaucus
open Crayon

def line : Alignment := {
  heading := some 299   -- west under 14th Street
  tracks := 2
  ties := {
    start := [
      (1, { way := 815767574, node := some ⟨-74.001761, 40.739409⟩ }),   -- the reference: tail track 1 west of 8th Avenue
      (2, { way := 554402300, reportOnly := true })]                     -- tail track 2 beside it
  }
  elements := [
    .tangent 226.369,
    .curve 3000 23 0.438,       -- the tail tracks' slight bend
    .tangent 478.533,           -- under 14th Street
    .curve (-150) 40 195.478,   -- right, north at the river
    .tangent 746.992,           -- under the line of 11th Avenue, no stop (see the module comment)
    .curve 200 40 395.504,      -- left, west under the Hudson
    .tangent 1171.149,          -- under the Hudson
    .curve (-600) 60 227.794,   -- right, onto the line through Union City
    .tangent 2453.122,          -- 14th Street, Palisade Avenue, Summit Avenue, Tonnelle Avenue
    .curve 800 60 171.990,      -- left, across the Meadowlands
    .tangent 1350.238]          -- to Secaucus Junction, and the tail tracks
  levels := [(⟨-74.0500, 40.7600⟩, .bridge)]   -- out of the Palisades east of Tonnelle Avenue
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6, groupedWith }

def stations : List Station := [
  station "14th Street" ⟨-74.0302, 40.7544⟩,
  station "Palisade Avenue" ⟨-74.0367, 40.7562⟩,
  station "Summit Avenue" ⟨-74.0439, 40.7582⟩,
  station "Tonnelle Avenue" ⟨-74.0516, 40.7605⟩,
  station "Secaucus Junction" ⟨-74.0705, 40.7624⟩]

def crayon : Crayon := {
  dir := "crayons/l-secaucus"
  output := "l_secaucus.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.001761, 40.739409⟩   -- the start tie node
  view := "13.4/40.752/-74.035"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end LSecaucus
