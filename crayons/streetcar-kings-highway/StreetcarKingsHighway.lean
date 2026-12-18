import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Bay Ridge
Parkway–Kings Highway–Flatlands Avenue streetcar, 18.5 km: from Shore Road along Bay Ridge
Parkway through Bay Ridge, Dyker Heights and Bensonhurst, along Kings Highway through Gravesend
and Midwood, then along Flatlands Avenue through Flatlands and Canarsie to East New York, and
up Fountain Avenue to Linden Boulevard. One of the plan's 278 km of streetcars, drawn on its
map as a black-and-white dotted line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street; where
it changes streets on divided Kings Highway and onto Flatlands Avenue, it cuts straight across
rather than following the carriageways; its end at Linden Boulevard, where the map joins it to
the Linden Boulevard line. -/
namespace StreetcarKingsHighway
open Crayon

def line : Alignment := {
  start := some ⟨-74.0358015, 40.6334552⟩
  bearing := 109.82
  tracks := 2
  elements := [
    .tangent 173.057,
    .curve 600 20 10.065,   -- left 2.9°
    .tangent 702.190,
    .curve (-200) 10 65.243,   -- right 21.6°
    .tangent 3972.512,
    .curve (-50) 10 27.759,   -- right 43.3°
    .tangent 199.750,
    .curve 25 10 21.662,   -- left 72.6°
    .tangent 1204.384,
    .curve 300 10 86.823,   -- left 18.5°
    .tangent 175.812,
    .curve 150 10 25.164,   -- left 13.4°
    .tangent 8.009,
    .curve 100 10 22.032,   -- left 18.4°
    .tangent 67.474,
    .curve (-300) 10 78.223,   -- right 16.8°
    .tangent 590.344,
    .curve 600 20 26.659,   -- left 4.5°
    .tangent 620.440,
    .curve (-600) 20 88.667,   -- right 10.4°
    .tangent 56.458,
    .curve 100 10 43.966,   -- left 30.9°
    .tangent 138.376,
    .curve (-600) 20 64.790,   -- right 8.1°
    .tangent 421.703,
    .curve 400 10 48.914,   -- left 8.4°
    .tangent 15.118,
    .curve (-200) 10 64.734,   -- right 21.4°
    .tangent 281.280,
    .curve 600 20 108.643,   -- left 12.3°
    .tangent 4749.677,
    .curve 600 9 0.023,   -- left 0.9°
    .tangent 342.593,
    .curve 600 20 59.638,   -- left 7.6°
    .tangent 247.550,
    .curve (-200) 10 57.493,   -- right 19.3°
    .tangent 1941.920,
    .curve (-200) 10 55.304,   -- right 18.7°
    .tangent 94.560,
    .curve 25 10 37.388,   -- left 108.6°
    .tangent 750.662,
    .curve (-25) 10 23.534,   -- right 76.9°
    .tangent 121.821]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "Narrows Avenue" ⟨-74.035608, 40.633316⟩,
  stop "Ridge Boulevard" ⟨-74.030190, 40.632032⟩,
  stop "4th Avenue" ⟨-74.024251, 40.630459⟩,
  stop "5th Avenue" ⟨-74.022406, 40.629346⟩,
  stop "7th Avenue" ⟨-74.018406, 40.626931⟩,
  stop "10th Avenue" ⟨-74.013801, 40.624154⟩,
  stop "12th Avenue" ⟨-74.009398, 40.621494⟩,
  stop "13th Avenue" ⟨-74.007194, 40.620163⟩,
  stop "15th Avenue" ⟨-74.002793, 40.617505⟩,
  stop "New Utrecht Avenue" ⟨-73.999711, 40.615642⟩,
  stop "18th Avenue" ⟨-73.995748, 40.613255⟩,
  stop "20th Avenue" ⟨-73.991535, 40.610706⟩,
  stop "Bay Parkway" ⟨-73.987335, 40.607806⟩,
  stop "West 12th Street" ⟨-73.984720, 40.605697⟩,
  stop "West 6th Street" ⟨-73.978847, 40.605041⟩,
  stop "Kings Place" ⟨-73.974611, 40.604470⟩,
  stop "East 3rd Street" ⟨-73.969736, 40.604483⟩,
  stop "Ocean Parkway" ⟨-73.966516, 40.605823⟩,
  stop "Coney Island Avenue" ⟨-73.961630, 40.607444⟩,
  stop "East 17th Street" ⟨-73.956250, 40.609659⟩,
  stop "Avenue P" ⟨-73.951564, 40.611316⟩,
  stop "Bedford Avenue" ⟨-73.948449, 40.613534⟩,
  stop "East 31st Street" ⟨-73.944389, 40.616256⟩,
  stop "East 37th Street" ⟨-73.938822, 40.618984⟩,
  stop "Flatbush Avenue" ⟨-73.935154, 40.621362⟩,
  stop "East 45th Street" ⟨-73.931970, 40.623416⟩,
  stop "Utica Avenue" ⟨-73.927428, 40.626365⟩,
  stop "Avenue J" ⟨-73.924068, 40.628528⟩,
  stop "East 58th Street" ⟨-73.920192, 40.631050⟩,
  stop "East 76th Street" ⟨-73.915999, 40.633749⟩,
  stop "East 80th Street" ⟨-73.913052, 40.635654⟩,
  stop "East 86th Street" ⟨-73.908656, 40.638497⟩,
  stop "Remsen Avenue" ⟨-73.905745, 40.640383⟩,
  stop "Rockaway Parkway" ⟨-73.900444, 40.643806⟩,
  stop "East 102nd Street" ⟨-73.896678, 40.646238⟩,
  stop "East 108th Street" ⟨-73.892024, 40.649450⟩,
  stop "Malta Street" ⟨-73.889334, 40.651509⟩,
  stop "Pennsylvania Avenue" ⟨-73.885991, 40.652956⟩,
  stop "Hendrix Street" ⟨-73.880374, 40.655360⟩,
  stop "Elton Street" ⟨-73.874694, 40.657810⟩,
  stop "Erskine Street" ⟨-73.870574, 40.659579⟩,
  stop "Logan Street" ⟨-73.867997, 40.660414⟩,
  stop "Wortman Avenue" ⟨-73.869561, 40.663773⟩,
  stop "Linden Boulevard" ⟨-73.871042, 40.667455⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-kings-highway"
  output := "streetcar_kings_highway.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-74.0358015, 40.6334552⟩   -- the start
  view := "12.6/40.625/-73.955"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarKingsHighway
