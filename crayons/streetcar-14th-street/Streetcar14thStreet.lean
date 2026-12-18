import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its
278 km of streetcars in dedicated lanes, the 14th Street crosstown and its run down Avenue D.
From Tenth Avenue east along 14th Street over the L (Eighth Avenue, the A, C and E; Seventh
Avenue, the 1, 2 and 3; Sixth Avenue, the F and M; Union Square, the 4, 5, 6, N, Q, R and W;
Third and First Avenues), past Avenue C, then south down Avenue D through the Lower East
Side's housing projects to Houston Street, and round a one-way terminal loop: down Columbia
Street, east along Delancey Street's service road, up Baruch Drive beside the FDR Drive and
west along Houston Street back to Avenue D.

Drawn along OSM's street centrelines (the map's dotted line, traced and georeferenced, follows
them), laid out by tangent points with tram radii and short spirals. The loop is one track
(`loop`), from the southbound track's end at Houston Street round to the northbound track's
start, laid out by hand with plain circular curves so it closes on it exactly.

Choices made without asking: the stops (the map draws none of its own): Tenth Avenue (a
terminal with buffer stops), Ninth, Eighth, Seventh, Sixth and Fifth Avenues, Union Square,
Third and First Avenues, Avenues A and C, and on Avenue D at 10th and 4th Streets, side
platforms of 40 m; from 14th Street onto Avenue D, a short new link on Avenue D's line across
the block between 13th and 14th Streets (14th Street runs on to the Con Edison plant, and
Avenue D stops at 13th Street); the loop's direction (counterclockwise, so both turns at its
ends are off and onto the right-hand tracks without crossing). -/
namespace Streetcar14thStreet
open Crayon

def line : Alignment := {
  start := some ⟨-74.0085846, 40.7423280⟩   -- 14th Street at Tenth Avenue
  bearing := 119.3799
  tracks := 2
  bufferAtEnd := some false   -- the loop carries on
  elements := [
    .tangent 340.869,           -- 14th Street: Tenth and Ninth Avenues
    .curve 300 1 1.887,
    .tangent 1970.657,          -- Eighth, Seventh, Sixth and Fifth Avenues, Union Square, Third Avenue
    .curve (-300) 8 15.777,     -- the jog at Second Avenue
    .tangent 6.739,
    .curve 300 8 15.431,
    .tangent 858.891,           -- First Avenue, Avenues A, B and C
    .curve 300 7 7.284,
    .tangent 99.380,
    .curve (-30) 8 40.618,      -- right, onto Avenue D's line
    .tangent 832.592]           -- Avenue D: 10th and 4th Streets, to 3rd Street
}

/-- the terminal loop, one track, counterclockwise: from the southbound track's end (`line`'s
track 1) round to the northbound track's (track 2), plain circular curves, the tangent points
where the streets' centrelines meet -/
def loop : Alignment := {
  start := some ⟨-73.97827933, 40.72078153⟩   -- `line`'s track 1 at its end
  bearing := 209.0205                          -- `line`'s end bearing
  tracks := 1
  bufferAtStart := some false
  bufferAtEnd := some false
  elements := [
    .tangent 24.635,
    .curve 25 0 3.216,          -- onto Columbia Street's line, across Houston Street
    .tangent 463.534,           -- down Columbia Street: Stanton and Rivington Streets
    .curve 25 0 39.266,         -- left, onto Delancey Street's service road
    .tangent 189.882,
    .curve 25 0 40.523,         -- left, up Baruch Drive
    .tangent 20.290,
    .curve 25 0 16.272,
    .tangent 32.980,
    .curve 25 0 6.451,
    .tangent 48.814,
    .curve (-25) 0 7.731,
    .tangent 12.941,
    .curve (-25) 0 7.140,
    .tangent 16.978,
    .curve (-25) 0 7.456,
    .tangent 17.364,
    .curve (-25) 0 4.455,
    .tangent 107.142,           -- Baruch Drive beside the FDR Drive
    .curve 25 0 4.545,
    .tangent 74.437,
    .curve 25 0 34.907,         -- left, onto Houston Street
    .tangent 108.685,           -- west along Houston Street
    .curve (-25) 0 39.857,      -- right, up Avenue D
    .tangent 82.879]            -- onto `line`'s track 2 at its end
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Tenth Avenue" ⟨-74.00775, 40.74189⟩,
  stop "Ninth Avenue" ⟨-74.00420, 40.74047⟩,
  stop "Eighth Avenue" ⟨-74.00212, 40.73958⟩,
  stop "Seventh Avenue" ⟨-73.99936, 40.73842⟩,
  stop "Sixth Avenue" ⟨-73.99649, 40.73722⟩,
  stop "Fifth Avenue" ⟨-73.99272, 40.73563⟩,
  stop "Union Square" ⟨-73.99033, 40.73461⟩,
  stop "Third Avenue" ⟨-73.98680, 40.73315⟩,
  stop "First Avenue" ⟨-73.98224, 40.73123⟩,
  stop "Avenue A" ⟨-73.98010, 40.73031⟩,
  stop "Avenue C" ⟨-73.97540, 40.72833⟩,
  stop "East 10th Street" ⟨-73.97530, 40.72470⟩,
  stop "East 4th Street" ⟨-73.97756, 40.72158⟩,
  { name := "Rivington Street", on := "loop", near := ⟨-73.97995, 40.71755⟩, length := 40,
    platforms := [{ ref := "A", outside := some 1, width := 2.5 }], edgeGap := 1.4 }]

def crayon : Crayon := {
  dir := "crayons/streetcar-14th-street"
  output := "streetcar_14th_street.geojson"
  alignments := [("line", line), ("loop", loop)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-74.0085846, 40.7423280⟩   -- the start
  view := "14/40.731/-73.990"
  level := .surface
  replaced := fun _ _ _ => []
}

end Streetcar14thStreet
