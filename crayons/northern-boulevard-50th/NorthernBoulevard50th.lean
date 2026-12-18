import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Northern
Boulevard–50th Street line ("17 km (2 el), $3.8 billion"), one of the plan's four new trunk
lines, its New York part: from Port Imperial in Weehawken under the Hudson, crosstown under
50th Street, under the East River to Long Island City, and out along Northern Boulevard through
Jackson Heights, Corona and Flushing to the LIRR's Broadway station.

The plan's map names no new stations; they are named here after the streets by its dots: Port
Imperial (the HBLR's), 10th Avenue (at 51st Street), 50th Street (between Eighth Avenue and
Broadway, linking the C/E's and the 1's stations), 47th–50th Streets–Rockefeller Center,
Lexington Avenue (the 6's 51st Street and the E's 53rd Street), Vernon Boulevard (by 44th
Drive), Court Square, Queens Plaza, 39th Street, Northern Boulevard (the M/R's), 69th Street
(the IBX), 82nd Street, Junction Boulevard, 108th Street, 126th Street (Citi Field), Main
Street (shared with the 7's Whitestone branch, `seven-whitestone`), Parsons Boulevard, 150th
Street and Broadway.

It starts free at Port Imperial, where the plan's line carries on west into New Jersey (another
crayon's), runs straight under the Hudson onto 50th Street at Ninth Avenue, under 50th Street
to First Avenue, bends south-east under the East River to Vernon Boulevard and east under 44th
Drive to Court Square, swings north-east into Queens Plaza and east along the north edge of
Sunnyside Yard, as the plan's line does (south of the IND under Northern Boulevard), onto
Northern Boulevard by the M/R's station, and under it to 108th Street. There it climbs onto a
viaduct along Northern Boulevard past Citi Field and over Flushing Creek, back underground
before Main Street, and on under Northern Boulevard to a terminal at Broadway. Laid out by
`crayon plan` along straights through the plan's stations (within 25 m of the plan's points,
except where noted).

Choices made without asking: two tracks 3.7 m apart, in tunnel except the 2.3 km viaduct from
east of 108th Street to west of Main Street (the plan's "2 el", whose ends it does not show);
side platforms of 183 m (600 ft); Queens Plaza's platforms are on the straight east of the
existing station, 200 m from the plan's point, which sits on the curve into 39th Avenue;
39th Street is on the straight 110 m north of the plan's point; 150th Street is 120 m west of
it, off the curve towards Broadway; 150 m of tail track past Broadway; no track connection to
any other line. -/
namespace NorthernBoulevard50th
open Crayon

def line : Alignment := {
  start := some ⟨-74.0135, 40.7764⟩   -- Port Imperial, where the plan's line carries on west into New Jersey
  bearing := 124.7
  tracks := 2
  bufferAtStart := some false   -- the line carries on west
  elements := [
    .tangent 2415.194,          -- Port Imperial; under the Hudson; 10th Avenue
    .curve 3000 60 240.486,     -- left, onto 50th Street
    .tangent 1716.225,          -- under 50th Street: 50th Street, Rockefeller Center, Lexington Avenue
    .curve (-3000) 60 647.662,  -- right, under the East River
    .tangent 248.829,
    .curve 600 60 313.126,      -- left, onto 44th Drive
    .tangent 1008.204,          -- Vernon Boulevard, Court Square
    .curve 220 40 222.777,      -- left, north-east towards Queens Plaza
    .tangent 14.891,
    .curve (-300) 40 237.482,   -- right, east along Sunnyside Yard
    .tangent 5869.581,          -- Queens Plaza, 39th Street, Northern Boulevard, 69th, 82nd Street, Junction Boulevard
    .curve (-3000) 60 163.563,
    .tangent 213.646,           -- 108th Street
    .curve 3000 60 351.937,
    .tangent 627.125,
    .curve 400 40 89.344,       -- left, with Northern Boulevard past Citi Field
    .tangent 404.550,           -- 126th Street
    .curve (-400) 40 115.047,   -- right, over Flushing Creek
    .tangent 1128.625,
    .curve (-3000) 51 0.793,
    .tangent 944.891,           -- Main Street, Parsons Boulevard, 150th Street
    .curve (-400) 40 135.284,   -- right, with Northern Boulevard
    .tangent 122.878,
    .curve (-3000) 60 299.901,
    .tangent 773.314]           -- Broadway, and the tail tracks
  levels := [
    (⟨-73.8598, 40.7580⟩, .bridge),    -- up onto the viaduct, east of 108th Street
    (⟨-73.8368, 40.7633⟩, .tunnel)]    -- down, west of Main Street
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Port Imperial" ⟨-74.0123, 40.7758⟩,
  station "10th Avenue" ⟨-73.9915, 40.7651⟩,
  station "50th Street" ⟨-73.9849, 40.7618⟩,
  station "47th–50th Streets–Rockefeller Center" ⟨-73.9811, 40.7601⟩,
  station "Lexington Avenue" ⟨-73.9706, 40.7557⟩,
  station "Vernon Boulevard" ⟨-73.9500, 40.7473⟩,
  station "Court Square" ⟨-73.9440, 40.7468⟩,
  station "Queens Plaza" ⟨-73.9345, 40.7497⟩,
  station "39th Street" ⟨-73.9219, 40.7512⟩,
  station "Northern Boulevard" ⟨-73.9062, 40.7530⟩,
  station "69th Street" ⟨-73.8991, 40.7538⟩,
  station "82nd Street" ⟨-73.8855, 40.7553⟩,
  station "Junction Boulevard" ⟨-73.8741, 40.7566⟩,
  station "108th Street" ⟨-73.8632, 40.7578⟩,
  station "126th Street" ⟨-73.8450, 40.7612⟩,
  station "Main Street" ⟨-73.8292, 40.7640⟩,
  station "Parsons Boulevard" ⟨-73.8241, 40.7645⟩,
  station "150th Street" ⟨-73.8172, 40.7652⟩,
  station "Broadway" ⟨-73.8030, 40.7620⟩]

def crayon : Crayon := {
  dir := "crayons/northern-boulevard-50th"
  output := "northern_boulevard_50th.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.7
  origin := ⟨-74.0135, 40.7764⟩   -- the start
  view := "12.4/40.760/-73.905"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end NorthernBoulevard50th
