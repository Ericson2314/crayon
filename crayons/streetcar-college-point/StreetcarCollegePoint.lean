import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the College Point
streetcar, 8.5 km of streetcar, double track on the surface in its own lanes. From College Point
at 20th Avenue (their 7's Whitestone extension passes nearby) west along 20th Avenue and down
College Point Boulevard to Flushing, along 36th Avenue, Northern Boulevard and Main Street to
Flushing–Main Street (the 7), along 41st Avenue and down College Point Boulevard, and along the
Horace Harding Expressway's service road across Flushing Meadows to Junction Boulevard, where it
meets the Junction Boulevard line by Queens Boulevard.

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. The streets through downtown Flushing (36th Avenue, Northern Boulevard, Main
Street, 41st Avenue) are chosen by matching the drawn line, which is too coarse there to tell;
it ends at Junction Boulevard, where the drawn line meets the one from LaGuardia. -/
namespace StreetcarCollegePoint
open Crayon

def line : Alignment := {
  start := some ⟨-73.83798741, 40.78167419⟩   -- 20th Avenue
  bearing := 269.7481
  tracks := 2
  elements := [
    .tangent 637.706,
    .curve 30 0 45.491,   -- left 86.9°
    .tangent 501.743,
    .curve (-250) 5 10.815,   -- right 3.6°
    .tangent 99.805,
    .curve (-80) 0 17.431,   -- right 12.5°
    .tangent 60.057,
    .curve 80 0 21.163,   -- left 15.2°
    .tangent 38.339,
    .curve 100 12 26.897,   -- left 22.3°
    .tangent 19.470,
    .curve 40 0 26.138,   -- left 37.4°
    .tangent 3.328,
    .curve (-80) 0 23.069,   -- right 16.5°
    .tangent 57.145,
    .curve (-800) 5 12.109,   -- right 1.2°
    .tangent 861.947,
    .curve 80 0 23.209,   -- left 16.6°
    .tangent 84.057,
    .curve (-80) 0 16.749,   -- right 12.0°
    .tangent 35.062,
    .curve (-80) 0 22.365,   -- right 16.0°
    .tangent 349.665,
    .curve (-80) 0 17.645,   -- right 12.6°
    .tangent 74.264,
    .curve 30 0 43.699,   -- left 83.5°
    .tangent 132.569,
    .curve 35 0 31.250,   -- left 51.2°
    .tangent 3.855,
    .curve (-40) 0 33.137,   -- right 47.5°
    .tangent 67.848,
    .curve (-25) 0 23.320,   -- right 53.4°
    .tangent 0.616,
    .curve (-35) 0 14.795,   -- right 24.2°
    .tangent 137.146,
    .curve (-250) 5 10.624,   -- right 3.6°
    .tangent 340.887,
    .curve (-35) 0 48.887,   -- right 80.0°
    .tangent 341.541,
    .curve 40 0 50.964,   -- left 73.0°
    .tangent 41.480,
    .curve (-60) 0 18.416,   -- right 17.6°
    .tangent 13.686,
    .curve 60 0 18.074,   -- left 17.3°
    .tangent 383.928,
    .curve (-100) 13 26.688,   -- right 22.7°
    .tangent 370.576,
    .curve (-80) 0 54.936,   -- right 39.3°
    .tangent 75.441,
    .curve 120 4 10.980,   -- left 7.2°
    .tangent 52.707,
    .curve 60 0 20.237,   -- left 19.3°
    .tangent 174.959,
    .curve (-60) 0 18.689,   -- right 17.8°
    .tangent 62.946,
    .curve (-80) 0 23.371,   -- right 16.7°
    .tangent 79.395,
    .curve (-80) 0 44.694,   -- right 32.0°
    .tangent 65.989,
    .curve 60 0 20.387,   -- left 19.5°
    .tangent 2.025,
    .curve 100 13 27.478,   -- left 23.2°
    .tangent 232.422,
    .curve (-150) 5 10.676,   -- right 6.0°
    .tangent 84.388,
    .curve (-200) 5 10.411,   -- right 4.4°
    .tangent 359.076,
    .curve (-150) 5 10.942,   -- right 6.1°
    .tangent 151.203,
    .curve 80 0 16.050,   -- left 11.5°
    .tangent 80.035,
    .curve (-80) 0 22.804,   -- right 16.3°
    .tangent 302.398,
    .curve (-150) 5 11.711,   -- right 6.4°
    .tangent 258.805,
    .curve 150 5 10.141,   -- left 5.8°
    .tangent 806.658]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "20th Avenue" ⟨-73.83828, 40.78167⟩,
  station "124th Street" ⟨-73.84413, 40.78165⟩,
  station "23rd Avenue" ⟨-73.84609, 40.77861⟩,
  station "28th Avenue" ⟨-73.84539, 40.77296⟩,
  station "31st Avenue" ⟨-73.84180, 40.76950⟩,
  station "32nd Avenue" ⟨-73.83843, 40.76656⟩,
  station "Northern Boulevard" ⟨-73.83563, 40.76281⟩,
  station "Prince Street" ⟨-73.83379, 40.76228⟩,
  station "Roosevelt Avenue" ⟨-73.83015, 40.75955⟩,
  station "Sanford Avenue" ⟨-73.83321, 40.75466⟩,
  station "Blossom Avenue" ⟨-73.83243, 40.75129⟩,
  station "Lawrence Street" ⟨-73.83311, 40.74840⟩,
  station "Meadow Lake Drive" ⟨-73.83830, 40.74407⟩,
  station "Van Cleef Street" ⟨-73.84832, 40.73902⟩,
  station "108th Street" ⟨-73.85205, 40.73770⟩,
  station "99th Street" ⟨-73.85884, 40.73597⟩,
  station "Junction Boulevard" ⟨-73.86450, 40.73431⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-college-point"
  output := "streetcar_college_point.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.83798741, 40.78167419⟩   -- the start
  view := "14.3/40.7580/-73.8472"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarCollegePoint
