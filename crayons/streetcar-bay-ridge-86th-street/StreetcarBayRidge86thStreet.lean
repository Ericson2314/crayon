import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 86th
Street–Avenue U streetcar, 10.5 km: from Bay Ridge–86th Street along 86th Street through Dyker
Heights and Bensonhurst, then along Avenue U through Gravesend, Homecrest and Marine Park to
Flatbush Avenue at Kings Plaza. One of the plan's 278 km of streetcars, drawn on its map as a
black-and-white dotted line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street. -/
namespace StreetcarBayRidge86thStreet
open Crayon

def line : Alignment := {
  start := some ⟨-74.0305633, 40.6233473⟩
  bearing := 107.44
  tracks := 2
  elements := [
    .tangent 142.400,
    .curve (-200) 10 61.107,   -- right 20.4°
    .tangent 90.156,
    .curve (-600) 7 0.293,   -- right 0.7°
    .tangent 4666.228,
    .curve 40 10 22.639,   -- left 46.8°
    .tangent 4006.268,
    .curve 80 10 34.625,   -- left 32.0°
    .tangent 1249.812,
    .curve 600 20 77.830,   -- left 9.3°
    .tangent 37.079]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "3rd Avenue" ⟨-74.030224, 40.623266⟩,
  stop "4th Avenue" ⟨-74.027882, 40.622497⟩,
  stop "Fort Hamilton Parkway" ⟨-74.024220, 40.620288⟩,
  stop "7th Avenue" ⟨-74.020981, 40.618338⟩,
  stop "12th Avenue" ⟨-74.015892, 40.615255⟩,
  stop "14th Avenue" ⟨-74.011480, 40.612595⟩,
  stop "Bay 10th Street" ⟨-74.008548, 40.610825⟩,
  stop "17th Avenue" ⟨-74.004621, 40.608456⟩,
  stop "New Utrecht Avenue" ⟨-74.001276, 40.606435⟩,
  stop "21st Avenue" ⟨-73.995830, 40.603138⟩,
  stop "Bay Parkway" ⟨-73.993584, 40.601803⟩,
  stop "Bay 37th Street" ⟨-73.988425, 40.598661⟩,
  stop "West 13th Street" ⟨-73.984139, 40.596087⟩,
  stop "West 9th Street" ⟨-73.980062, 40.596227⟩,
  stop "Van Sicklen Street" ⟨-73.974745, 40.596813⟩,
  stop "East 1st Street" ⟨-73.970263, 40.597307⟩,
  stop "Ocean Parkway" ⟨-73.965184, 40.597868⟩,
  stop "Coney Island Avenue" ⟨-73.960891, 40.598342⟩,
  stop "East 16th Street" ⟨-73.955182, 40.598968⟩,
  stop "Ocean Avenue" ⟨-73.951121, 40.599419⟩,
  stop "Bedford Avenue" ⟨-73.946339, 40.599940⟩,
  stop "Nostrand Avenue" ⟨-73.941598, 40.600464⟩,
  stop "Gerritsen Avenue" ⟨-73.934813, 40.601876⟩,
  stop "Marine Park" ⟨-73.931277, 40.604165⟩,
  stop "East 36th Street" ⟨-73.927482, 40.606623⟩,
  stop "Kings Plaza" ⟨-73.923453, 40.609327⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-bay-ridge-86th-street"
  output := "streetcar_bay_ridge_86th_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-74.0305633, 40.6233473⟩   -- the start
  view := "14/40.65/-73.95"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarBayRidge86thStreet
