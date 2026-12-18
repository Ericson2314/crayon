import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Flatbush
Avenue streetcar, 11.9 km, a branch of the Brooklyn Bridge trunk: from the bridge down Brooklyn
Bridge Boulevard and Tillary Street onto Flatbush Avenue Extension and Flatbush Avenue, past
Atlantic Terminal, Grand Army Plaza, Prospect Park and Flatbush Junction to Kings Plaza at
Avenue U. One of the plan's 278 km of streetcars, drawn on its map as a black-and-white dotted
line.

Traced from the map (georeferenced on its subway stations), routed along the OpenStreetMap
centrelines of the streets it follows, and laid out by `crayon plan` with a free start; each
curve keeps within about 4 m of its street corner.

Choices made without asking: the stops (the map marks only transfers), about every 400 m at
cross streets, with 40 m side platforms; tracks 3.2 m apart in the middle of the street; the
start at the Brooklyn end of the Brooklyn Bridge, where the trunk the plan carries over the
bridge (elevated, subway-surface style) is drawn to by its own crayon. -/
namespace StreetcarFlatbushAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.9894385, 40.700371⟩
  bearing := 129.81
  tracks := 2
  bufferAtStart := some false   -- carries on from the Brooklyn Bridge trunk
  elements := [
    .tangent 11.795,
    .curve (-60) 7 0.074,   -- right 6.8°
    .tangent 33.445,
    .curve (-100) 10 34.847,   -- right 25.7°
    .tangent 6.334,
    .curve (-100) 10 24.409,   -- right 19.7°
    .tangent 306.455,
    .curve 25 10 28.936,   -- left 89.2°
    .tangent 292.021,
    .curve (-25) 10 18.912,   -- right 66.3°
    .tangent 774.268,
    .curve 600 20 63.687,   -- left 8.0°
    .tangent 1645.480,
    .curve (-600) 20 29.059,   -- right 4.7°
    .tangent 26.751,
    .curve (-60) 10 22.524,   -- right 31.1°
    .tangent 3.860,
    .curve 40 10 19.916,   -- left 42.9°
    .tangent 201.408,
    .curve (-600) 20 64.968,   -- right 8.1°
    .tangent 1365.079,
    .curve (-150) 10 50.187,   -- right 23.0°
    .tangent 225.812,
    .curve 600 20 30.041,   -- left 4.8°
    .tangent 988.430,
    .curve (-600) 20 48.057,   -- right 6.5°
    .tangent 388.928,
    .curve 600 20 60.386,   -- left 7.7°
    .tangent 117.695,
    .curve 150 10 57.030,   -- left 25.6°
    .tangent 486.019,
    .curve 600 20 3.077,   -- left 2.2°
    .tangent 2422.091,
    .curve 600 13 0.692,   -- left 1.3°
    .tangent 1508.142]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.0 },
  { ref := "B", outside := some 2, width := 3.0 }]

/-- a stop: 40 m side platforms -/
def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4, tangentMargin := 5 }

def stations : List Station := [
  stop "Adams Street" ⟨-73.988013, 40.696089⟩,
  stop "Duffield Street" ⟨-73.984395, 40.695589⟩,
  stop "Myrtle Avenue" ⟨-73.983284, 40.693391⟩,
  stop "DeKalb Avenue" ⟨-73.981444, 40.689721⟩,
  stop "4th Avenue" ⟨-73.978007, 40.684667⟩,
  stop "5th Avenue" ⟨-73.976202, 40.682219⟩,
  stop "7th Avenue" ⟨-73.973000, 40.677779⟩,
  stop "8th Avenue" ⟨-73.971391, 40.675711⟩,
  stop "Grand Army Plaza" ⟨-73.969327, 40.672722⟩,
  stop "Botanic Garden" ⟨-73.966474, 40.668968⟩,
  stop "Prospect Park Zoo" ⟨-73.964127, 40.665628⟩,
  stop "Empire Boulevard" ⟨-73.962250, 40.662896⟩,
  stop "Rutland Road" ⟨-73.960475, 40.658556⟩,
  stop "Parkside Avenue" ⟨-73.959813, 40.655415⟩,
  stop "Church Avenue" ⟨-73.958649, 40.650162⟩,
  stop "Albemarle Road" ⟨-73.958142, 40.647543⟩,
  stop "Beverley Road" ⟨-73.957999, 40.644863⟩,
  stop "Avenue D" ⟨-73.955485, 40.640347⟩,
  stop "East 26th Street" ⟨-73.952602, 40.637476⟩,
  stop "Glenwood Road" ⟨-73.949262, 40.634333⟩,
  stop "Avenue H" ⟨-73.946297, 40.631537⟩,
  stop "East 34th Street" ⟨-73.943146, 40.628555⟩,
  stop "Avenue K" ⟨-73.939724, 40.625316⟩,
  stop "Kings Highway" ⟨-73.936451, 40.622226⟩,
  stop "Baughman Place" ⟨-73.933974, 40.619957⟩,
  stop "East 46th Street" ⟨-73.930410, 40.616750⟩,
  stop "East 49th Street" ⟨-73.927159, 40.613844⟩,
  stop "Kings Plaza" ⟨-73.924115, 40.611069⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-flatbush-avenue"
  output := "streetcar_flatbush_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.9894385, 40.700371⟩   -- the start
  view := "12.8/40.66/-73.96"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarFlatbushAvenue
