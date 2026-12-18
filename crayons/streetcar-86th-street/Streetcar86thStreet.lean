import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its
278 km of streetcars in dedicated lanes, the 86th Street crosstown. From Riverside Drive east
along West 86th Street (Broadway, the 1; Central Park West, the B and C), through Central Park
in the 86th Street transverse, a block up Fifth Avenue, and east along East 86th Street
(Lexington Avenue, the 4, 5 and 6; Second Avenue, the Q) to East End Avenue: the M86 bus's
route.

Drawn along the streets' centrelines in OSM (the map's dotted line, traced and georeferenced,
follows them), laid out by tangent points at their bends with tram radii (down to 25 m at the
turns on and off Fifth Avenue) and short spirals.

Choices made without asking: the stops (the map draws the line through the subway stations
but no stops of its own): Riverside Drive, Broadway, Columbus Avenue, Central Park West, Fifth
Avenue, Lexington, Second and York Avenues and East End Avenue, side platforms of 40 m, stub
terminals with buffer stops at both ends; the jog up Fifth Avenue between the transverse's
mouth at 84th Street and 86th Street, as the bus does. -/
namespace Streetcar86thStreet
open Crayon

def line : Alignment := {
  start := some ⟨-73.9801001, 40.7898368⟩   -- West 86th Street at Riverside Drive
  bearing := 118.9782
  tracks := 2
  elements := [
    .tangent 1016.258,          -- West 86th Street: Riverside Drive, Broadway, Columbus Avenue, Central Park West
    .curve 300 8 23.934,        -- into the transverse
    .tangent 86.753,
    .curve (-300) 8 56.783,
    .tangent 36.877,
    .curve 300 8 63.692,
    .tangent 115.939,
    .curve (-300) 8 20.810,
    .tangent 22.906,
    .curve (-100) 8 12.447,
    .tangent 8.687,
    .curve (-40) 7 7.202,
    .tangent 1.876,
    .curve (-50) 7 7.180,
    .tangent 67.280,
    .curve 100 8 14.442,
    .tangent 4.759,
    .curve 80 8 20.070,
    .tangent 33.256,
    .curve 200 8 58.423,        -- out of the park at 84th Street
    .tangent 76.943,
    .curve 25 8 28.886,         -- left, up Fifth Avenue
    .tangent 30.372,
    .curve (-25) 8 31.307,     -- right, onto East 86th Street
    .tangent 1451.921]          -- East 86th Street: Fifth, Lexington, Second, York and East End Avenues
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Riverside Drive" ⟨-73.97960, 40.78963⟩,
  stop "Broadway" ⟨-73.97700, 40.78853⟩,
  stop "Columbus Avenue" ⟨-73.97310, 40.78690⟩,
  stop "Central Park West" ⟨-73.97000, 40.78560⟩,
  stop "Fifth Avenue" ⟨-73.95880, 40.78090⟩,
  stop "Lexington Avenue" ⟨-73.95500, 40.77930⟩,
  stop "Second Avenue" ⟨-73.95130, 40.77775⟩,
  stop "York Avenue" ⟨-73.94780, 40.77628⟩,
  stop "East End Avenue" ⟨-73.94530, 40.77520⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-86th-street"
  output := "streetcar_86th_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9801001, 40.7898368⟩   -- the start
  view := "14.2/40.783/-73.963"
  level := .surface
  replaced := fun _ _ _ => []
}

end Streetcar86thStreet
