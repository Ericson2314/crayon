import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), third decade: the Southeast Line, the E from
Jamaica Center south-east over the LIRR Atlantic Branch to Springfield Boulevard, and with it
the plan's "LIRR Montauk Branch 3rd Track (Southeast Line)".

The two drawn lines are on two railways: the Southeast Line on the Atlantic Branch from
Jamaica through South Jamaica and Locust Manor, the third track on the Montauk Branch from
Jamaica through Hollis and St. Albans, the two meeting east of Springfield Boulevard. So the
subway takes over the Atlantic Branch's right of way between Jamaica and the junction, and the
LIRR trains that used it (to Far Rockaway, Long Beach and West Hempstead) run by the Montauk
Branch instead, on a new third track beside it. Drawn as one crayon with two alignments:

- `line`, the subway: off the end of the Archer Avenue line's lower-level tail tracks (the
  E's) east of Jamaica Center, out of the tunnel onto the Atlantic Branch's embankment, and
  down it to a terminal at Springfield Boulevard. Stations 109th Avenue, Linden Boulevard,
  Baisley Boulevard, Locust Manor (the LIRR's, rebuilt) and Springfield Boulevard, all within
  8 m of the plan's points. Laid out by `crayon plan` along a guide of straights through
  them.
- `third`, the LIRR: a third track on the west side of the Montauk Branch, from a switch off
  its eastbound track where it leaves the Main Line at Hall, around the curve over the Hillside
  yard leads, beside the branch through St. Albans, onto the Atlantic Branch's north track
  east of the junction. Laid out by `crayon plan` along the branch's westernmost track
  offset 4.5 m (`osm_rail.json`'s ways, not the plan's drawn line, which is that track to
  within a few metres), the last curve and straight fitted onto the tie.

The Atlantic Branch from the flyover east of Jamaica to the junction is in `replaced`: the
subway rebuilds it, and the parts it does not use (west of where it joins, and east of its tail
tracks) are no longer used.

Choices made without asking: the subway is the E's (the plan's line leaves from the Archer
Avenue line's lower level, by the E's tail tracks); it runs on the embankment, two tracks in
place of the LIRR's two (the levels' bridges over the streets are drawn as plain surface
track), and the ramp up from the tunnel is drawn at the portal only; side platforms of 183 m
(600 ft); 150 m of tail track past Springfield Boulevard; the third track is one track, as the
plan says, on the side towards the Atlantic Branch. -/
namespace SoutheastQueens
open Crayon

def line : Alignment := {
  heading := some 180   -- south, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 803030161, node := some ⟨-73.7974742, 40.6999427⟩ }),   -- the reference: tail track 2A, where its straight ends
      (2, { way := 803030165, reportOnly := true })]                       -- tail track 1A beside it (mapped on its curve there)
  }
  elements := [
    .tangent 98.825,
    .curve 300 40 101.812,      -- left, onto the Atlantic Branch
    .tangent 631.593,           -- 109th Avenue
    .curve 300 40 72.065,       -- left, with the branch
    .tangent 2954.083,          -- Linden Boulevard, Baisley Boulevard, Locust Manor
    .curve 3000 60 68.269,      -- left
    .tangent 818.802]           -- Springfield Boulevard, and the tail tracks
  levels := [
    (⟨-73.79621, 40.69692⟩, .surface)]   -- the portal, onto the embankment
}

def third : Alignment := {
  kind := some .rail   -- an LIRR track, in a subway crayon
  heading := some 73   -- east, off the Montauk Branch's eastbound track at Hall
  tracks := 1
  ties := {
    start := [(1, { way := 127690622, node := some ⟨-73.7854556, 40.7056396⟩ })]   -- Montauk Branch, eastbound
    «end» := [(1, { way := 30422982, node := some ⟨-73.7470663, 40.6666978⟩ })]     -- Atlantic Branch, north track, east of the junction
  }
  elements := [
    .tangent 18.304,
    .curve (-200) 32 0.000,     -- the switch, onto the west side
    .tangent 52.989,
    .curve (-400) 40 14.654,    -- right, round the curve off the Main Line
    .tangent 1.257,
    .curve (-300) 40 13.078,
    .tangent 1.991,
    .curve (-350) 40 26.400,
    .tangent 13.466,
    .curve (-250) 40 4.305,
    .tangent 2.764,
    .curve (-250) 39 0.000,
    .tangent 2.035,
    .curve (-300) 40 13.072,
    .tangent 277.827,           -- south-east, over the Hillside yard leads
    .curve (-3000) 60 128.844,
    .tangent 900.853,           -- Hollis
    .curve (-1500) 52 0.000,
    .tangent 16.844,
    .curve (-500) 40 22.294,
    .tangent 12.666,
    .curve (-500) 40 7.859,
    .tangent 458.303,           -- St. Albans
    .curve 2000 60 28.670,
    .tangent 2.906,
    .curve 1200 60 41.980,
    .tangent 989.996,
    .curve (-3000) 60 23.483,
    .tangent 3.605,
    .curve 3000 60 83.781,
    .tangent 152.693,
    .curve (-3000) 51 0.000,
    .tangent 358.131,
    .curve 600 35 0.000,
    .tangent 8.694,
    .curve 220 27 0.000,
    .tangent 6.961,
    .curve 250 27 0.000,
    .tangent .fit,
    .curve 250 30 .fit,         -- left, onto the Atlantic Branch (fit: arc from the bearings)
    .tangent .fit]              -- to the tie (fit: length)
  levels := [
    (⟨-73.7854556, 40.7056396⟩, .surface)]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "109th Avenue" ⟨-73.793725, 40.693469⟩,
  station "Linden Boulevard" ⟨-73.786837, 40.688490⟩,
  station "Baisley Boulevard" ⟨-73.773978, 40.680680⟩,
  station "Locust Manor" ⟨-73.765529, 40.675456⟩,
  station "Springfield Boulevard" ⟨-73.756418, 40.670391⟩]

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the Atlantic Branch from the flyover east of Jamaica to the junction with the Montauk Branch
  [294900028, 294900055, 50245136, 50245135, 50245123, 50245122, 50245126, 50245127, 50245121,
   50245120, 293437545, 293437527, 294900056, 294899997, 50245140, 50245142, 50245141, 50245143,
   50245139, 50245137, 50244958, 50244955, 50244989, 50244983, 50244987, 50244985, 50244978,
   50244980, 50244981, 50244982, 294894147, 294894144, 50244990, 50244992, 50244972, 50244971,
   50244974, 50244977, 5700612, 50244969, 50245049, 50245045, 50245029, 50245030, 50245035,
   50245034, 293470636, 293470641, 293470647, 293470643, 30420186, 50245032, 30420183, 50245037,
   294894141, 294894140, 50245028, 50245026, 50245051, 50245050, 50244968, 50244966, 50245006,
   50245003, 294894146, 294894143, 50245007, 50245000, 50244998, 50245001]

def crayon : Crayon := {
  dir := "crayons/southeast-queens"
  output := "southeast_queens.geojson"
  alignments := [("line", line), ("third", third)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.6   -- tail tracks 1A and 2A at the tie, as mapped
  origin := ⟨-73.7974742, 40.6999427⟩   -- the subway's start tie node
  view := "13.6/40.688/-73.773"
  level := .tunnel
  replaced
}

end SoutheastQueens
