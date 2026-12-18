import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): "A to Jamaica:
2.5 km, $500 million", the A train on from Ozone Park–Lefferts Boulevard to Jamaica.

The plan's line carries on east from Lefferts Boulevard along Liberty Avenue, with one station
(named here 131st Street, after the street by its dot), turns north beside the Van Wyck
Expressway and then east, to a station of its own at Sutphin Boulevard, drawn beside the
Archer Avenue line's Sutphin Boulevard–Archer Avenue–JFK Airport (a transfer to the E, the
J/Z, the LIRR and the AirTrain), not joined to it. So this is a terminal there.

It carries the Liberty Avenue el's two tracks on from their ends past Lefferts Boulevard,
down a ramp into a tunnel under Liberty Avenue, left along the west side of the Van Wyck, and
right under 94th Avenue to a terminal at Sutphin Boulevard, south of the Archer Avenue
station. Laid out by `crayon plan` on a guide of straights through the plan's points.

Choices made without asking: in tunnel past the ramp (the plan does not say; its line goes
under the LIRR's Jamaica throat); the terminal, which the plan's map puts on the turn east, is
on the straight beyond it, at Sutphin Boulevard; the tracks keep the tail tracks' spacing
(10.1 m); side platforms of 183 m (600 ft); 150 m of tail track past Sutphin Boulevard. -/
namespace AJamaica
open Crayon

def line : Alignment := {
  heading := some 77   -- east, along the tail tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 732954726, node := some ⟨-73.8244612, 40.6860845⟩ }),   -- the reference: tail track 1, at its end
      (2, { way := 824375581, reportOnly := true })]                         -- tail track 2 beside it (10.1 m; mapped bending in at its end)
  }
  elements := [
    .tangent 41.667,
    .curve 1000 60 269.509,     -- left, with Liberty Avenue
    .tangent 704.947,           -- 131st Street
    .curve 250 40 228.096,      -- left, north beside the Van Wyck
    .tangent 418.427,
    .curve (-150) 40 197.996,   -- right, east under 94th Avenue
    .tangent 738.919]           -- Sutphin Boulevard, and the tail tracks
  levels := [
    (⟨-73.8205, 40.6872⟩, .surface),   -- down the ramp off the el
    (⟨-73.8180, 40.6884⟩, .tunnel)]    -- the portal
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "131st Street" ⟨-73.8150, 40.6899⟩,
  station "Sutphin Boulevard" ⟨-73.8080, 40.6991⟩]

def crayon : Crayon := {
  dir := "crayons/a-jamaica"
  output := "a_jamaica.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 10.08   -- tail tracks 1 and 2 at the tie, as mapped
  origin := ⟨-73.8244612, 40.6860845⟩   -- the start tie node
  view := "15/40.692/-73.815"
  level := .bridge
  replaced := fun _ _ _ => []
}

end AJamaica
