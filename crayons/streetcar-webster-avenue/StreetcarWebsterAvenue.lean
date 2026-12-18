import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Webster Avenue
line. From Gun Hill Road down Webster Avenue past the Botanical Garden and Fordham Plaza to
Claremont, then by Brook Avenue to 149th Street.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends. -/
namespace StreetcarWebsterAvenue
open Crayon

def line : Alignment := {
  start := some ⟨-73.871949, 40.877048⟩   -- Webster Avenue at Gun Hill Road
  bearing := 204.0878
  tracks := 2
  elements := [
    .tangent 14.304,
    .curve (-25) 1 0.632,   -- right 3.7°
    .tangent 318.038,
    .curve (-500) 10 33.307,   -- right 5.0°
    .tangent 130.837,
    .curve (-500) 10 34.146,   -- right 5.1°
    .tangent 115.637,
    .curve (-500) 10 130.529,   -- right 16.1°
    .tangent 386.652,
    .curve 500 10 12.956,   -- left 2.6°
    .tangent 523.144,
    .curve 500 10 81.274,   -- left 10.5°
    .tangent 248.493,
    .curve (-500) 10 33.842,   -- right 5.0°
    .tangent 186.042,
    .curve 500 10 68.890,   -- left 9.0°
    .tangent 139.603,
    .curve 500 10 69.047,   -- left 9.1°
    .tangent 88.853,
    .curve 500 10 6.966,   -- left 1.9°
    .tangent 1201.272,
    .curve 500 10 18.825,   -- left 3.3°
    .tangent 1171.943,
    .curve (-500) 10 16.398,   -- right 3.0°
    .tangent 303.522,
    .curve 500 10 15.201,   -- left 2.9°
    .tangent 753.452,
    .curve 80 10 26.778,   -- left 26.3°
    .tangent 2.633,
    .curve (-100) 10 35.530,   -- right 26.1°
    .tangent 10.777,
    .curve 300 10 88.665,   -- left 18.8°
    .tangent 52.422,
    .curve 500 10 139.287,   -- left 17.1°
    .tangent 46.585,
    .curve 100 10 48.188,   -- left 33.3°
    .tangent 20.694,
    .curve (-30) 10 18.852,   -- right 55.1°
    .tangent 1.427,
    .curve 80 10 32.865,   -- left 30.7°
    .tangent 1.622,
    .curve (-150) 10 59.992,   -- right 26.7°
    .tangent 7.154,
    .curve (-250) 10 72.815,   -- right 19.0°
    .tangent 857.021,
    .curve 25 10 12.209,   -- left 50.9°
    .tangent 0.933,
    .curve 30 10 10.303,   -- left 38.8°
    .tangent 155.329]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Parkside Place" ⟨-73.87449, 40.87357⟩,
  stop "East 202nd Street" ⟨-73.87839, 40.87028⟩,
  stop "Bedford Park Boulevard" ⟨-73.88362, 40.86726⟩,
  stop "East 195th Street" ⟨-73.88810, 40.86425⟩,
  stop "East 189th Street" ⟨-73.89256, 40.86052⟩,
  stop "East 184th Street" ⟨-73.89526, 40.85674⟩,
  stop "East 180th Street" ⟨-73.89810, 40.85231⟩,
  stop "East Tremont Avenue" ⟨-73.90093, 40.84776⟩,
  stop "East 174th Street" ⟨-73.90292, 40.84418⟩,
  stop "Claremont Parkway" ⟨-73.90535, 40.83979⟩,
  stop "East 169th Street" ⟨-73.90877, 40.83396⟩,
  stop "East 167th Street" ⟨-73.91049, 40.83074⟩,
  stop "East 159th Street" ⟨-73.91117, 40.82150⟩,
  stop "Westchester Avenue" ⟨-73.91419, 40.81627⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-webster-avenue"
  output := "streetcar_webster_avenue.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.871949, 40.877048⟩   -- the start
  view := "13/40.85/-73.895"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarWebsterAvenue
