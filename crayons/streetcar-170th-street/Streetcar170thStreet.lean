import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): one of its 278
km of streetcars in dedicated lanes (the map's black-and-white dotted lines), the 170th Street
crosstown. From the Washington Bridge down Edward L. Grant Highway and along 170th, 169th and
168th Streets to Whitlock Avenue on the 6.

Drawn along the streets' centrelines in OSM: the map's dotted line, georeferenced on the subway
stations, routed along the streets under it, and laid out by `crayon plan` with tram radii (25
m, tighter only at a few awkward corners) and short spirals.

Choices made without asking: the stops (the map draws none of its own), about every 500 m at
cross streets, on straights, named after the cross street; side platforms of 40 m; stub
terminals with buffer stops at both ends. -/
namespace Streetcar170thStreet
open Crayon

def line : Alignment := {
  start := some ⟨-73.922662, 40.844364⟩   -- Washington Bridge, Bronx end
  bearing := 194.9622
  tracks := 2
  elements := [
    .tangent 11.567,
    .curve 25 2 0.522,   -- left 5.8°
    .tangent 27.149,
    .curve 300 5 75.012,   -- left 15.3°
    .tangent 12.972,
    .curve 300 5 79.975,   -- left 16.2°
    .tangent 164.324,
    .curve (-300) 5 92.341,   -- right 18.6°
    .tangent 17.061,
    .curve (-250) 5 86.617,   -- right 21.0°
    .tangent 10.434,
    .curve 80 5 83.252,   -- left 63.2°
    .tangent 83.837,
    .curve 30 5 10.259,   -- left 29.1°
    .tangent 1.766,
    .curve 25 5 15.565,   -- left 47.1°
    .tangent 24.733,
    .curve (-30) 5 13.312,   -- right 35.0°
    .tangent 0.789,
    .curve (-50) 5 16.059,   -- right 24.1°
    .tangent 498.040,
    .curve 500 5 19.590,   -- left 2.8°
    .tangent 336.563,
    .curve (-40) 5 24.810,   -- right 42.7°
    .tangent 0.250,
    .curve (-50) 5 34.627,   -- right 45.4°
    .tangent 108.648,
    .curve 25 5 24.938,   -- left 68.6°
    .tangent 8.950,
    .curve 30 5 22.196,   -- left 51.9°
    .tangent 4.069,
    .curve 30 5 24.888,   -- left 57.1°
    .tangent 116.378,
    .curve (-40) 5 19.357,   -- right 34.9°
    .tangent 0.520,
    .curve (-30) 5 23.229,   -- right 53.9°
    .tangent 640.949,
    .curve (-500) 5 159.580,   -- right 18.9°
    .tangent 82.295,
    .curve 500 5 45.406,   -- left 5.8°
    .tangent 580.811]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  stop "Nelson Avenue" ⟨-73.92239, 40.84188⟩,
  stop "Inwood Avenue" ⟨-73.92103, 40.83800⟩,
  stop "Grand Concourse" ⟨-73.91587, 40.83639⟩,
  stop "Findlay Avenue" ⟨-73.91120, 40.83472⟩,
  stop "Webster Avenue" ⟨-73.90925, 40.83288⟩,
  stop "Third Avenue" ⟨-73.90503, 40.83275⟩,
  stop "Prospect Avenue" ⟨-73.89757, 40.82942⟩,
  stop "Tiffany Street" ⟨-73.89507, 40.82803⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-170th-street"
  output := "streetcar_170th_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  transferRadius := 150
  stations
  trackSpacing := 3.2
  origin := ⟨-73.922662, 40.844364⟩   -- the start
  view := "14/40.84/-73.905"
  level := .surface
  replaced := fun _ _ _ => []
}

end Streetcar170thStreet
