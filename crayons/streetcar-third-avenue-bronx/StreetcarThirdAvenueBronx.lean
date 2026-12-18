import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the Bronx's Third
Avenue line. From Fordham Plaza down Third Avenue through Tremont, Claremont and the Hub at
149th Street to 138th Street and over the Third Avenue Bridge into Manhattan, ending at
Lexington Avenue and 125th Street (the 4, 5 and 6).

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends; from the bridge by East 129th Street and Lexington
Avenue, as the map draws it. -/
namespace StreetcarThirdAvenueBronx
open Crayon

def line : Alignment := {
  start := some ⟨-73.891126, 40.860026⟩   -- Third Avenue at Fordham Road
  bearing := 179.61
  tracks := 2
  levels := [(⟨-73.930575, 40.808528⟩, .bridge), (⟨-73.934212, 40.806833⟩, .surface)]
  elements := [
    .tangent 290.581,
    .curve 500 10 124.863,   -- left 15.5°
    .tangent 98.454,
    .curve (-120) 10 26.909,   -- right 17.6°
    .tangent 4.770,
    .curve (-60) 10 24.378,   -- right 32.8°
    .tangent 468.790,
    .curve 500 10 108.507,   -- left 13.6°
    .tangent 967.868,
    .curve (-500) 10 59.516,   -- right 8.0°
    .tangent 662.372,
    .curve 500 10 9.783,   -- left 2.3°
    .tangent 335.965,
    .curve 500 10 52.192,   -- left 7.1°
    .tangent 342.913,
    .curve 500 10 16.541,   -- left 3.0°
    .tangent 530.557,
    .curve (-500) 10 52.831,   -- right 7.2°
    .tangent 125.926,
    .curve (-80) 10 24.824,   -- right 24.9°
    .tangent 1.114,
    .curve (-120) 10 39.260,   -- right 23.5°
    .tangent 81.922,
    .curve 100 10 18.357,   -- left 16.2°
    .tangent 1.171,
    .curve 60 10 19.948,   -- left 28.6°
    .tangent 193.379,
    .curve (-500) 10 31.298,   -- right 4.7°
    .tangent 76.424,
    .curve (-500) 10 69.218,   -- right 9.1°
    .tangent 248.245,
    .curve (-500) 10 111.580,   -- right 13.9°
    .tangent 967.640,
    .curve 500 10 79.346,   -- left 10.2°
    .tangent 47.875,
    .curve 500 10 52.826,   -- left 7.2°
    .tangent 1.973,
    .curve (-500) 10 93.104,   -- right 11.8°
    .tangent 90.711,
    .curve (-500) 10 77.195,   -- right 10.0°
    .tangent 260.677,
    .curve (-80) 10 11.515,   -- right 15.4°
    .tangent 1.426,
    .curve (-60) 10 12.469,   -- right 21.5°
    .tangent 2.355,
    .curve 80 10 82.568,   -- left 66.3°
    .tangent 187.456]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "East 188th Street" ⟨-73.89112, 40.85890⟩,
  stop "East 183rd Street" ⟨-73.89090, 40.85412⟩,
  stop "East 181st Street" ⟨-73.89343, 40.85140⟩,
  stop "East Tremont Avenue" ⟨-73.89618, 40.84667⟩,
  stop "East 174th Street" ⟨-73.89836, 40.84235⟩,
  stop "Claremont Parkway" ⟨-73.90117, 40.83820⟩,
  stop "East 170th Street" ⟨-73.90352, 40.83501⟩,
  stop "East 168th Street" ⟨-73.90584, 40.83106⟩,
  stop "Franklin Avenue" ⟨-73.90765, 40.82670⟩,
  stop "Brook Avenue" ⟨-73.91070, 40.82233⟩,
  stop "East 153rd Street" ⟨-73.91460, 40.81840⟩,
  stop "East 148th Street" ⟨-73.91859, 40.81554⟩,
  stop "East 142nd Street" ⟨-73.92375, 40.81286⟩,
  stop "East 127th Street" ⟨-73.93648, 40.80568⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-third-avenue-bronx"
  output := "streetcar_third_avenue_bronx.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.891126, 40.860026⟩   -- the start
  view := "13/40.835/-73.905"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarThirdAvenueBronx
