import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026) builds on the Interborough Express, the MTA's
light-rail line in design (the plan's "current" layer): from Brooklyn Army Terminal along the
LIRR Bay Ridge Branch and the CSX Fremont Secondary through Brooklyn and Queens to Roosevelt
Avenue in Jackson Heights, nineteen stations, crossing or meeting most of the subway lines it
passes. The freight tracks stay; the IBX runs on its own two tracks beside them, in the Bay
Ridge Branch's open cut and on the Fremont Secondary's embankments.

Drawn over the IBX as OpenStreetMap maps it, `railway=proposed` (way 1500048595, one line for
both tracks, "routing approximate per proposal documents", stations from the MTA's documents),
and in its place: the overlay removes the mapped line. Laid out by `crayon plan` along that
way, within 7 m of it throughout, at a free start on the way's south-west end, north of
Brooklyn Army Terminal; to Roosevelt Avenue, ending 120 m north of it where the Astoria
extension (`ibx-astoria`) carries on (the mapped way runs on 130 m further). From Brooklyn
Army Terminal the line loops south and east round the 65th Street Yard's throat on curves of
60–120 m, as mapped, then follows the Bay Ridge Branch and the Fremont Secondary.

The stations are the mapped ones, where OSM has them (its names differ for three: Flatbush–
Nostrand Avenue for Nostrand Avenue, Linden Boulevard for New Lots Avenue–Linden Boulevard,
Atlantic Avenue for Broadway Junction); Sutter Avenue, which OSM does not have, is at the
plan's point. The mapped line bends at most of its stations, so 8th Avenue is on a curve of
500 m, Eliot Avenue of 600 m, Wilson Avenue of 900 m, Myrtle, Metropolitan and Grand Avenues of
2000 m, Brooklyn Army Terminal, New Utrecht and Livonia Avenues of 2500–3000 m; the rest are on
straights.

Choices made without asking: side platforms of 120 m (the MTA plans light-rail trains, not
600 ft subway trains); tracks 4 m apart, either side of the mapped line; all of it drawn at
the corridor's own level, `surface`, the cuts, embankments and the freight line's bridges
included (OSM puts some stations at levels −1 to 2). -/
namespace Ibx
open Crayon

def line : Alignment := {
  bufferAtEnd := some false   -- the IBX–Astoria extension carries on from here
  start := some ⟨-74.0235315, 40.6441925⟩   -- the mapped line's end, north of Brooklyn Army Terminal
  bearing := 219.1                          -- south-west, along it to the station
  tracks := 2
  elements := [
    .tangent 20.324,
    .curve (-2500) 60 52.954,   -- right 2.6°
    .tangent 101.758,
    .curve 120 31 0.322,   -- left 15.0°
    .tangent 0.300,
    .curve 60 40 0.516,   -- left 38.7°
    .tangent 22.077,
    .curve 60 26 0.446,   -- left 25.3°
    .tangent 0.515,
    .curve 120 29 0.728,   -- left 14.2°
    .tangent 305.728,
    .curve 400 40 8.691,   -- left 7.0°
    .tangent 3.164,
    .curve 250 40 13.826,   -- left 12.3°
    .tangent 832.021,
    .curve (-500) 40 13.376,   -- right 6.1°
    .tangent 10.463,
    .curve (-500) 40 42.519,   -- right 9.5°
    .tangent 7.702,
    .curve (-1500) 60 36.368,   -- right 3.7°
    .tangent 966.950,
    .curve (-2500) 60 65.715,   -- right 2.9°
    .tangent 72.419,
    .curve 150 35 0.206,   -- left 13.4°
    .tangent 2.276,
    .curve 300 40 17.771,   -- left 11.0°
    .tangent 15.504,
    .curve 300 40 18.132,   -- left 11.1°
    .tangent 2.687,
    .curve 300 40 20.971,   -- left 11.6°
    .tangent 12.484,
    .curve 1500 42 0.991,   -- left 1.6°
    .tangent 529.533,
    .curve 3000 60 187.779,   -- left 4.7°
    .tangent 589.425,
    .curve (-3000) 60 156.856,   -- right 4.1°
    .tangent 2426.883,
    .curve 1000 60 107.772,   -- left 9.6°
    .tangent 38.486,
    .curve 600 60 38.771,   -- left 9.4°
    .tangent 3.743,
    .curve 900 60 60.304,   -- left 7.7°
    .tangent 1074.983,
    .curve 500 40 2.270,   -- left 4.8°
    .tangent 0.875,
    .curve 500 40 17.922,   -- left 6.6°
    .tangent 741.176,
    .curve (-3000) 60 236.143,   -- right 5.7°
    .tangent 1367.988,
    .curve 500 40 30.294,   -- left 8.1°
    .tangent 4.079,
    .curve 300 40 22.452,   -- left 11.9°
    .tangent 39.554,
    .curve 350 40 63.893,   -- left 17.0°
    .tangent 51.817,
    .curve 150 34 0.574,   -- left 13.2°
    .tangent 7.971,
    .curve 200 32 0.200,   -- left 9.2°
    .tangent 478.684,
    .curve 3000 60 6.419,   -- left 1.3°
    .tangent 2038.941,
    .curve (-700) 60 100.468,   -- right 13.1°
    .tangent 76.989,
    .curve (-350) 40 7.865,   -- right 7.8°
    .tangent 3.864,
    .curve (-250) 40 1.155,   -- right 9.4°
    .tangent 12.900,
    .curve (-900) 60 187.196,   -- right 15.7°
    .tangent 162.223,
    .curve 2000 60 290.704,   -- left 10.0°
    .tangent 119.078,
    .curve (-2000) 60 63.961,   -- right 3.6°
    .tangent 5.478,
    .curve (-800) 60 62.419,   -- right 8.8°
    .tangent 427.773,
    .curve 2000 60 163.028,   -- left 6.4°
    .tangent 99.432,
    .curve 500 40 58.653,   -- left 11.3°
    .tangent 0.581,
    .curve 800 60 71.741,   -- left 9.4°
    .tangent 265.744,
    .curve (-1200) 60 52.122,   -- right 5.4°
    .tangent 8.104,
    .curve (-2000) 60 90.089,   -- right 4.3°
    .tangent 680.297,
    .curve 1500 60 166.002,   -- left 8.6°
    .tangent 111.791,
    .curve 500 40 17.216,   -- left 6.6°
    .tangent 0.328,
    .curve 1000 60 31.207,   -- left 5.2°
    .tangent 2.746,
    .curve 1000 60 80.299,   -- left 8.0°
    .tangent 255.235,
    .curve 2000 60 72.994,   -- left 3.8°
    .tangent 12.530,
    .curve 2000 60 61.045,   -- left 3.5°
    .tangent 281.924,
    .curve 3000 60 214.717,   -- left 5.2°
    .tangent 363.635,
    .curve 3000 60 113.876,   -- left 3.3°
    .tangent 706.486]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 120, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Brooklyn Army Terminal" ⟨-74.0243317, 40.6434456⟩,
  station "4th Avenue" ⟨-74.0197056, 40.6371667⟩,
  station "8th Avenue" ⟨-74.0097418, 40.6344187⟩,
  station "New Utrecht Avenue" ⟨-73.9977725, 40.6272933⟩,
  station "McDonald Avenue" ⟨-73.9759525, 40.6274356⟩,
  station "East 16th Street" ⟨-73.9607474, 40.6292579⟩,
  station "Nostrand Avenue" ⟨-73.9483483, 40.6305368⟩,   -- OSM: Flatbush–Nostrand Avenue
  station "Utica Avenue" ⟨-73.9284518, 40.6370355⟩,
  station "Remsen Avenue" ⟨-73.9134141, 40.6474837⟩,
  station "New Lots Avenue–Linden Boulevard" ⟨-73.8997686, 40.6578760⟩,   -- OSM: Linden Boulevard
  station "Livonia Avenue" ⟨-73.9008357, 40.6641654⟩,
  station "Sutter Avenue" ⟨-73.901965, 40.668827⟩,   -- the plan's; not in OSM
  station "Broadway Junction" ⟨-73.9041713, 40.6766158⟩,   -- OSM: Atlantic Avenue
  station "Wilson Avenue" ⟨-73.9043091, 40.6890315⟩,
  station "Myrtle Avenue" ⟨-73.8935537, 40.7016856⟩,
  station "Metropolitan Avenue" ⟨-73.8892100, 40.7116550⟩,
  station "Eliot Avenue" ⟨-73.8848907, 40.7229001⟩,
  station "Grand Avenue" ⟨-73.8862497, 40.7302679⟩,
  station "Roosevelt Avenue" ⟨-73.8942285, 40.7461084⟩]

def crayon : Crayon := {
  dir := "crayons/ibx"
  output := "ibx.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.0
  origin := ⟨-74.0235315, 40.6441925⟩   -- the start
  view := "12.2/40.685/-73.955"
  level := .surface
  replaced := fun _ _ _ => [1500048595]   -- the IBX as OSM maps it, proposed
}

end Ibx
