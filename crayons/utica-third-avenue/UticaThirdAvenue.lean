import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): Utica–3rd
Avenue, 27.5 km, one of the plan's four new trunk lines. It takes over the IND Eighth Avenue
Line's local tracks from Washington Heights down St. Nicholas Avenue (existing track, not
drawn), leaves them south of 125th Street, and runs in tunnel under the east side of Central
Park and down Third Avenue, east under Houston Street and the East River to Williamsburg,
through Bushwick and down Utica Avenue to Kings Plaza.

Drawn from the north. The two local tracks run on straight down St. Nicholas Avenue where the
express tracks between them curve away onto Eighth Avenue (the southbound track crossing the
express tracks on a flying junction), drawing in to the line's spacing (`sb` and `nb`, each an
S-curve from the main line's start onto its local). Then: Central Park North–110th Street (the
2 and 3); a curve right under Harlem Meer onto a straight under the park 150 m inside Fifth
Avenue, 86th Street at the transverse road; out of the park under the East 60s by an S-curve
onto Third Avenue; down Third Avenue (59th, 53rd, 42nd, 34th, 23rd and 14th Streets, Astor
Place); a sharp curve left under the Bowery onto Houston Street (Second Avenue, the F; Avenue
C); straight on under the East River, Houston Street's line reaching Williamsburg at Grand
Street (Bedford Avenue); a little left through Metropolitan Avenue–Lorimer Street (the G and
L); a curve right onto a straight across Bushwick (Montrose Avenue, the L; Myrtle
Avenue–Broadway, the J, M and Z; Gates Avenue) to Utica Avenue at Fulton Street (the A and C);
down Utica Avenue (Crown Heights–Utica Avenue, the 3 and 4; Empire Boulevard, Church Avenue,
Clarendon Road, Kings Highway at the IBX, Flatlands Avenue, Avenue N) and left at Avenue S to a
terminal at Kings Plaza. Laid out by `crayon plan` along straights fitted to the streets (Fifth
and Third Avenues, Houston Street and Utica Avenue from OSM); the stations are the map's dots,
traced from the full-resolution map and georeferenced on its existing stations.

Choices made without asking: the map's new stations are unnamed, so they are named for the
cross streets (or the transfer) nearest them; the junction is drawn as the map's line leaves
the locals, under St. Nicholas Avenue just south of where the express tracks turn for Eighth
Avenue, and the local tracks' curves onto Eighth Avenue are left as they are (the map does not
say what becomes of the Central Park West locals); under the park the line keeps to a
straight 150 m inside Fifth Avenue; between the park and Third Avenue it cuts under the blocks
of the East 60s on an S-curve (300 m); Second Avenue is set between Second and First Avenues,
beside the F's platforms, off the Bowery curve (200 m); the Bushwick straight runs from
Montrose Avenue to Utica Avenue at Fulton Street under the blocks a little west of Malcolm X
Boulevard; Empire Boulevard is set about 130 m south of the street so its platforms stand clear
of the bend in Utica Avenue; south of Eastern Parkway the line is on `utica-avenue`'s straight,
with that crayon's stations (the two crayons are not in the same overlay); side platforms of
183 m (600 ft, the IND's); 150 m of tail track past Kings Plaza. -/
namespace UticaThirdAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.952845, 40.8061418⟩   -- the band's centre, 300 m south of the ties, midway between the locals' lines
  bearing := 177.4                          -- the locals' bearing under St. Nicholas Avenue
  tracks := 2
  bufferAtStart := some false               -- `sb` and `nb` carry on to the locals
  elements := [
    .tangent 1045.697,          -- under St. Nicholas Avenue: Central Park North–110th Street
    .curve (-400) 40 179.860,   -- right, under Harlem Meer
    .tangent 2674.519,          -- under the park, inside Fifth Avenue: 86th Street
    .curve 300 40 267.575,      -- left, out of the park
    .tangent 520.509,           -- under the East 60s
    .curve (-300) 40 267.565,   -- right, onto Third Avenue
    .tangent 4717.472,          -- under Third Avenue: 59th Street to Astor Place
    .curve 200 40 297.503,      -- left under the Bowery, onto Houston Street
    .tangent 2594.801,          -- Second Avenue, Avenue C, under the East River: Bedford Avenue
    .curve 800 60 104.809,      -- left, along Grand Street
    .tangent 1367.087,          -- Metropolitan Avenue–Lorimer Street
    .curve (-300) 40 283.228,   -- right, into Bushwick
    .tangent 2920.793,          -- Montrose Avenue, Myrtle Avenue–Broadway, Gates Avenue
    .curve (-600) 60 170.826,   -- right, onto Utica Avenue at Fulton Street
    .tangent 2033.390,          -- Utica Avenue, Crown Heights–Utica Avenue
    .curve 600 60 30.585,       -- left, with Utica Avenue south of Eastern Parkway
    .tangent 5316.125,          -- Empire Boulevard to Avenue N
    .curve 400 40 204.131,      -- left at Avenue S, towards Kings Plaza
    .tangent 667.058]           -- Kings Plaza, and the tail tracks
}

/-- the southbound track, from the main line's start north onto the southbound local: an
S-curve out to the local's line -/
def sb : Alignment := {
  start := some ⟨-73.95286753, 40.80614103⟩   -- `line`'s track 1 at its start
  bearing := 357.4
  tracks := 1
  bufferAtStart := some false
  ties := {
    «end» := [(1, { way := 685546721, node := some ⟨-73.9530489, 40.8088414⟩ })]   -- the southbound local (track 1), on the straight north of the express tracks' curve
  }
  elements := [
    .tangent 20,
    .curve 1000 0 40,           -- left, out towards the local (2.3°)
    .tangent .fit,
    .curve (-1000) 0 .fit,      -- right, onto the local's line
    .tangent .fit]              -- along the local to the tie
}

/-- the northbound track, from the main line's start north onto the northbound local -/
def nb : Alignment := {
  start := some ⟨-73.95282247, 40.80614257⟩   -- `line`'s track 2 at its start
  bearing := 357.4
  tracks := 1
  bufferAtStart := some false
  ties := {
    «end» := [(1, { way := 685340794, node := some ⟨-73.9529066, 40.8088463⟩ })]   -- the northbound local (track 2)
  }
  elements := [
    .tangent 20,
    .curve (-1000) 0 40,        -- right, out towards the local (2.3°)
    .tangent .fit,
    .curve 1000 0 .fit,         -- left, onto the local's line
    .tangent .fit]              -- along the local to the tie
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Central Park North–110th Street" ⟨-73.9527, 40.7995⟩,
  station "86th Street" ⟨-73.9604, 40.7815⟩,
  station "59th Street" ⟨-73.96659, 40.76156⟩,
  station "53rd Street" ⟨-73.96941, 40.75771⟩,
  station "42nd Street" ⟨-73.97447, 40.75077⟩,
  station "34th Street" ⟨-73.97813, 40.74574⟩,
  station "23rd Street" ⟨-73.98315, 40.73884⟩,
  station "14th Street–Third Avenue" ⟨-73.98719, 40.7333⟩,
  station "Astor Place" ⟨-73.98948, 40.73015⟩,
  station "Second Avenue–Houston Street" ⟨-73.9885, 40.7228⟩,
  station "Avenue C" ⟨-73.98134, 40.72065⟩,
  station "Bedford Avenue–Grand Street" ⟨-73.9641, 40.7155⟩,
  station "Metropolitan Avenue–Lorimer Street" ⟨-73.9514, 40.7131⟩,
  station "Montrose Avenue" ⟨-73.939838, 40.707654⟩,
  station "Myrtle Avenue–Broadway" ⟨-73.9365, 40.6973⟩,
  station "Gates Avenue" ⟨-73.933, 40.6886⟩,
  station "Utica Avenue" ⟨-73.9302, 40.6788⟩,
  station "Crown Heights–Utica Avenue" ⟨-73.9311, 40.6688⟩,
  station "Empire Boulevard" ⟨-73.93145, 40.6619⟩,
  station "Church Avenue" ⟨-73.930388, 40.651704⟩,
  station "Clarendon Road" ⟨-73.929583, 40.644451⟩,
  station "Kings Highway" ⟨-73.928703, 40.635894⟩,
  station "Flatlands Avenue" ⟨-73.927736, 40.626266⟩,
  station "Avenue N" ⟨-73.926913, 40.618915⟩,
  station "Kings Plaza" ⟨-73.922, 40.6097⟩]

def crayon : Crayon := {
  dir := "crayons/utica-third-avenue"
  output := "utica_third_avenue.geojson"
  alignments := [("line", line), ("sb", sb), ("nb", nb)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.8
  origin := ⟨-73.952845, 40.8061418⟩   -- the main line's start
  view := "12.2/40.722/-73.955"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end UticaThirdAvenue
