import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its
278 km of streetcars in dedicated lanes, the Manhattan end of the line over the Queensboro
Bridge, which "would share the bridge's grade separation from traffic into Manhattan". From
Lexington Avenue (the 59th Street station: the 4, 5, 6, N, R and W) east along East 60th
Street, up onto the bridge's north outer roadway (today the bike path, where the Queensboro
Bridge trolleys ran until 1957) between Second and First Avenues, and across the East River
and Roosevelt Island to the bridge's Queens end at Queens Plaza, where the Queens streetcars
carry on.

Drawn along OSM's centrelines of East 60th Street and the outer roadway, laid out by tangent
points with tram radii and short spirals; the move across from the street onto the roadway
between Second and First Avenues is an S of two flat curves.

Choices made without asking: the north outer roadway rather than the lower level's inner
lanes; the terminal on 60th Street at Lexington Avenue (the map's line starts beside the 59th
Street station) with a buffer stop, and a stop at Second Avenue; no stop on the bridge (the
old trolley's Roosevelt Island elevator stop is not on the map); the line ends without buffer
stops at the bridge's Queens end, for the Queens lines to carry on from. -/
namespace StreetcarQueensboroBridge
open Crayon

def line : Alignment := {
  start := some ⟨-73.9676674, 40.7628515⟩   -- East 60th Street at Lexington Avenue
  bearing := 119.3084
  tracks := 2
  bufferAtEnd := some false   -- the Queens lines carry on
  elements := [
    .tangent 353.520,           -- East 60th Street: Lexington, Third and Second Avenues
    .curve (-300) 7 7.110,      -- onto the approach
    .tangent 282.795,           -- up the approach to First Avenue
    .curve (-150) 8 10.100,     -- the S onto the outer roadway
    .tangent 4.984,
    .curve 100 8 9.046,
    .tangent 352.909,           -- the bridge: York Avenue and the East River's west channel
    .curve (-300) 1 2.213,      -- Roosevelt Island
    .tangent 1544.308]          -- over the east channel and Long Island City, down to Queens Plaza
  levels := [
    (⟨-73.96120, 40.75990⟩, .bridge),    -- the approach, from First Avenue
    (⟨-73.94180, 40.75148⟩, .surface)]   -- down at Queens Plaza
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Lexington Avenue" ⟨-73.96690, 40.76250⟩,
  stop "Second Avenue" ⟨-73.96465, 40.76155⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-queensboro-bridge"
  output := "streetcar_queensboro_bridge.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9676674, 40.7628515⟩   -- the start
  view := "14.4/40.757/-73.954"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarQueensboroBridge
