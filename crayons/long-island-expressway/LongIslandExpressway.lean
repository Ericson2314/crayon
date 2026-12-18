import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), second decade: the Long Island Expressway
line, the "Queens Super-Express": from the IND 63rd Street Line in Long Island City, beside the
LIRR Main Line through Woodside and Elmhurst, then along the Long Island Expressway across
Queens to 188th Street, with stations at 46th Street, 51st Avenue, Woodhaven Boulevard, 99th
Street, 108th Street, Main Street, Kissena Boulevard, 164th Street, Utopia Parkway and 188th
Street.

It leaves the 63rd Street Line's two tracks where they turn east under Northern Boulevard to
join the Queens Boulevard Line, and carries straight on south-east (the Queens bypass the
63rd Street tunnel was first built for), under Sunnyside Yard, then east under the streets
north of the expressway (46th Street) to the LIRR Main Line at Woodside. It crosses under the
Main Line, comes up beside it on its north side past the Fremont Industrial Track's junction,
in the spare room of its right of way (51st Avenue), goes back underground before Woodhaven Boulevard, swings north-east onto the
Long Island Expressway's line and runs under it (Woodhaven Boulevard, 99th Street, 108th
Street, Flushing Meadows, Main Street, Kissena Boulevard, 164th Street, Utopia Parkway) to a
terminal at 188th Street. Laid out from tangent points on the plan's line (straights fitted to
its drawn stretches, within 35 m of it); the stations are the plan's.

Choices made without asking: the 63rd Street Line's subway tracks as the start, not the LIRR's
Grand Central Branch beside them that the plan's line begins on (the plan says it uses the
63rd Street tunnel and the Main Line's spare room; the tie to the subway is our reading); side
platforms of 183 m (600 ft), the IND's; the tracks keep the 63rd Street Line's spacing
(4.5 m); in tunnel everywhere but beside the Main Line, the surface stretch from past the
Fremont Industrial Track to just before Woodhaven Boulevard (the ramps are drawn at the
portals);
the plan's line runs on the Main Line's own tracks, so this runs 18 m north of the drawn line
there; Main Street is set about 120 m east and Kissena Boulevard about 130 m west of the plan's
points, both of which sit at bends of the plan's line, so the platforms stand on straights;
200 m of tail track past 188th Street. -/
namespace LongIslandExpressway
open Crayon

def line : Alignment := {
  heading := some 125   -- south-east, on from the 63rd Street Line
  tracks := 2
  ties := {
    start := [
      (2, { way := 46340252, node := some ⟨-73.9366383, 40.7509458⟩ }),   -- the reference: 63rd Street Line track 1, where it starts its curve east
      (1, { way := 818927670 })]                                            -- track 2 beside it (4.5 m), whose curve starts 0.5 m further on
  }
  elements := [
    .tangent 1309.442,          -- under Sunnyside Yard
    .curve 500 40 188.191,      -- left, east
    .tangent 1663.988,          -- 46th Street
    .curve (-800) 60 209.784,   -- right, under the Main Line, onto its north side
    .tangent 1724.375,          -- beside the Main Line: 51st Avenue
    .curve 800 60 621.052,      -- left, north-east onto the Long Island Expressway
    .tangent 1964.105,          -- under the expressway: Woodhaven Boulevard, 99th Street, 108th Street
    .curve 800 60 100.083,      -- left
    .tangent 615.540,           -- Flushing Meadows
    .curve (-800) 60 502.287,   -- right, east
    .tangent 627.141,
    .curve (-300) 40 37.848,    -- right
    .tangent 953.229,           -- Main Street, Kissena Boulevard
    .curve 300 40 70.699,       -- left
    .tangent 1308.081,          -- 164th Street
    .curve 500 40 156.809,      -- left, east-north-east
    .tangent 929.675]           -- Utopia Parkway, 188th Street, and the tail tracks
  levels := [
    (⟨-73.891595, 40.737471⟩, .surface),   -- the portal beside the Main Line, past the Fremont Industrial Track
    (⟨-73.882427, 40.733676⟩, .tunnel)]   -- the portal before Woodhaven Boulevard
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "46th Street" ⟨-73.918729, 40.743001⟩,
  station "51st Avenue" ⟨-73.889527, 40.736629⟩,   -- beside the Main Line, by the plan's point on it
  station "Woodhaven Boulevard" ⟨-73.869012, 40.733002⟩,
  station "99th Street" ⟨-73.858788, 40.735830⟩,
  station "108th Street" ⟨-73.851981, 40.737582⟩,
  station "Main Street" ⟨-73.824038, 40.741789⟩,
  station "Kissena Boulevard" ⟨-73.816716, 40.739413⟩,
  station "164th Street" ⟨-73.804745, 40.738385⟩,
  station "Utopia Parkway" ⟨-73.793007, 40.739108⟩,
  station "188th Street" ⟨-73.786899, 40.740844⟩]

def crayon : Crayon := {
  dir := "crayons/long-island-expressway"
  output := "long_island_expressway.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.53   -- 63rd Street Line tracks 1 and 2 at the tie, as mapped
  origin := ⟨-73.9366383, 40.7509458⟩   -- the start tie node
  view := "12.6/40.742/-73.862"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end LongIslandExpressway
