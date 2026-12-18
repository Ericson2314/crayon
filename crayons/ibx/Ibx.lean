import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026) builds on the Interborough Express, the MTA's
light-rail line in design (the plan's "current" layer): from Brooklyn Army Terminal along the
LIRR Bay Ridge Branch and the CSX Fremont Secondary through Brooklyn and Queens to Roosevelt
Avenue in Jackson Heights, nineteen stations, crossing or meeting most of the subway lines it
passes. The freight tracks stay; the IBX runs on its own two tracks beside them, in the Bay
Ridge Branch's open cut and on the Fremont Secondary's embankments.

Laid out by `crayon plan` along the freight track itself (the route through the OSM tracks
nearest the plan's line, smoothed over about 120 m) shifted 6 m to its left, west and north of
it, where the corridor's old second track or open ground mostly is; within 8 m of that line.
From Brooklyn Army Terminal, a station on a short spur north from the 65th Street Yard
throat, at a free start; to Roosevelt Avenue, with a short tail north of
it, where the Astoria extension (`ibx-astoria`) carries on.

Choices made without asking: side platforms of 120 m (the MTA plans light-rail trains, not
600 ft subway trains); tracks 4 m apart; the line 6 m left of the freight track throughout
(so on the west end of the Bay Ridge cut it takes the place of two of the yard approach's
freight tracks, and by New Lots Avenue it is close beside the Canarsie Line's yard tracks);
all of it drawn at the corridor's own level, `surface`, the cuts, embankments and the freight
line's bridges included. Where the mapped freight route moves from one track to another
(Livonia Avenue, Wilson Avenue to Myrtle Avenue) the line is drawn over the corridor's other
freight tracks rather than strictly beside them. Brooklyn Army Terminal's spur is drawn
straight north from the yard throat, along First Avenue's industrial track, not north-east as
the plan sketches it, so its station is on a straight. 4th Avenue is 50 m east of the plan's
point, off the curve at the yard throat; 8th Avenue, New Lots Avenue–Linden Boulevard, Myrtle
Avenue and Eliot Avenue are on the corridor's curves of 900–1200 m, the rest on straights or
curves of 2500 m and more. -/
namespace Ibx
open Crayon

def line : Alignment := {
  bufferAtEnd := some false   -- the IBX–Astoria extension carries on from here
  start := some ⟨-74.02288, 40.64555⟩   -- north of Brooklyn Army Terminal's platforms
  bearing := 194                        -- south, to the yard throat
  tracks := 2
  elements := [
    .tangent 578.986,
    .curve 130 40 108.122,   -- left 65.3°
    .tangent 43.426,
    .curve 900 60 41.531,   -- left 6.5°
    .tangent 11.843,
    .curve 500 40 70.571,   -- left 12.7°
    .tangent 683.362,
    .curve (-900) 60 99.840,   -- right 10.2°
    .tangent 13.428,
    .curve (-1000) 60 92.883,   -- right 8.8°
    .tangent 909.536,
    .curve 3000 60 87.731,   -- left 2.8°
    .tangent 156.595,
    .curve 250 40 15.536,   -- left 12.7°
    .tangent 4.548,
    .curve 300 40 11.954,   -- left 9.9°
    .tangent 1.911,
    .curve 250 40 21.063,   -- left 14.0°
    .tangent 11.885,
    .curve 2000 60 169.425,   -- left 6.6°
    .tangent 343.239,
    .curve 3000 60 162.840,   -- left 4.3°
    .tangent 738.353,
    .curve (-3000) 60 140.116,   -- right 3.8°
    .tangent 2351.309,
    .curve 1000 60 16.545,   -- left 4.4°
    .tangent 12.631,
    .curve 600 60 16.273,   -- left 7.3°
    .tangent 2.815,
    .curve 600 60 35.704,   -- left 9.1°
    .tangent 21.117,
    .curve 2000 60 138.523,   -- left 5.7°
    .tangent 736.340,
    .curve 3000 60 68.240,   -- left 2.4°
    .tangent 1.227,
    .curve 1500 60 167.440,   -- left 8.7°
    .tangent 740.968,
    .curve (-3000) 60 188.226,   -- right 4.7°
    .tangent 1396.124,
    .curve 400 40 37.436,   -- left 11.1°
    .tangent 9.658,
    .curve 300 40 19.558,   -- left 11.4°
    .tangent 3.331,
    .curve 200 40 29.074,   -- left 19.8°
    .tangent 8.277,
    .curve 1200 60 299.673,   -- left 17.2°
    .tangent 375.885,
    .curve 3000 52 0.000,   -- left 1.0°
    .tangent 1860.474,
    .curve (-1500) 60 94.427,   -- right 5.9°
    .tangent 48.100,
    .curve (-500) 40 45.756,   -- right 9.8°
    .tangent 21.093,
    .curve (-500) 40 49.132,   -- right 10.2°
    .tangent 8.653,
    .curve (-500) 40 34.326,   -- right 8.5°
    .tangent 2.572,
    .curve (-500) 40 61.236,   -- right 11.6°
    .tangent 246.798,
    .curve 2000 60 282.575,   -- left 9.8°
    .tangent 134.224,
    .curve (-1500) 60 46.552,   -- right 4.1°
    .tangent 11.176,
    .curve (-1000) 60 51.747,   -- right 6.4°
    .tangent 27.672,
    .curve (-3000) 60 133.430,   -- right 3.7°
    .tangent 49.516,
    .curve 2500 60 126.644,   -- left 4.3°
    .tangent 24.001,
    .curve 1200 60 82.123,   -- left 6.8°
    .tangent 13.732,
    .curve 700 60 67.819,   -- left 10.5°
    .tangent 0.641,
    .curve 1200 60 87.139,   -- left 7.0°
    .tangent 154.849,
    .curve (-3000) 60 402.115,   -- right 8.8°
    .tangent 635.042,
    .curve 1000 60 26.545,   -- left 5.0°
    .tangent 5.786,
    .curve 1000 60 40.251,   -- left 5.7°
    .tangent 2.245,
    .curve 1200 60 73.675,   -- left 6.4°
    .tangent 53.099,
    .curve 1000 60 77.472,   -- left 7.9°
    .tangent 9.441,
    .curve 2000 60 101.703,   -- left 4.6°
    .tangent 110.198,
    .curve 3000 60 176.516,   -- left 4.5°
    .tangent 105.032,
    .curve 3000 60 112.258,   -- left 3.3°
    .tangent 138.949,
    .curve 3000 60 128.746,   -- left 3.6°
    .tangent 394.202,
    .curve 3000 60 102.301,   -- left 3.1°
    .tangent 633.406]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 120, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Brooklyn Army Terminal" ⟨-74.023247, 40.644419⟩,
  station "4th Avenue" ⟨-74.019241, 40.636871⟩,   -- 50 m east of the plan's point, off the curve
  station "8th Avenue" ⟨-74.010136, 40.634478⟩,
  station "New Utrecht Avenue" ⟨-73.997548, 40.626929⟩,
  station "McDonald Avenue" ⟨-73.976917, 40.627262⟩,
  station "East 16th Street" ⟨-73.961177, 40.629184⟩,
  station "Nostrand Avenue" ⟨-73.947970, 40.630528⟩,
  station "Utica Avenue" ⟨-73.928594, 40.636862⟩,
  station "Remsen Avenue" ⟨-73.913595, 40.647299⟩,
  station "New Lots Avenue–Linden Boulevard" ⟨-73.899712, 40.657954⟩,
  station "Livonia Avenue" ⟨-73.900763, 40.663944⟩,
  station "Sutter Avenue" ⟨-73.901965, 40.668827⟩,
  station "Broadway Junction" ⟨-73.904078, 40.676704⟩,
  station "Wilson Avenue" ⟨-73.904188, 40.689142⟩,
  station "Myrtle Avenue" ⟨-73.893550, 40.701763⟩,
  station "Metropolitan Avenue" ⟨-73.889290, 40.711604⟩,
  station "Eliot Avenue" ⟨-73.884923, 40.722858⟩,
  station "Grand Avenue" ⟨-73.886346, 40.730343⟩,
  station "Roosevelt Avenue" ⟨-73.894425, 40.746260⟩]

def crayon : Crayon := {
  dir := "crayons/ibx"
  output := "ibx.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .lightRail
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.0
  origin := ⟨-74.02288, 40.64555⟩   -- the start
  view := "12.2/40.685/-73.955"
  level := .surface
  replaced := fun _ _ _ => []
}

end Ibx
