import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the Main Street
streetcar, 9.2 km of streetcar, double track on the surface in its own lanes. The
Bronx–Whitestone Bridge streetcar's Queens part: from the bridge's Queens end at 14th Avenue
down Parsons Boulevard, Willets Point Boulevard and Union Street into Flushing, along Northern
Boulevard to Main Street, and down Main Street past Flushing–Main Street (the 7), Queens College
and Kew Gardens Hills to Queens Boulevard at Briarwood (the E and F).

Traced from the map's dotted line (georeferenced on its OpenStreetMap basemap), matched to the
OpenStreetMap street centrelines it follows, and laid out along them as `crayon plan` does, with
a streetcar's radii and short or no spirals: free start, no ties.

Choices made without asking: the map shows no stops on this line, so the stops are placed about
every 500 m at cross streets (names from the cross streets); 40 m side platforms; buffer stops
at both ends. It starts at the bridge's Queens end, at 14th Avenue; the bridge itself is the
Bronx's part; the streets from the bridge to Flushing (Parsons Boulevard, Willets Point
Boulevard, Union Street) are chosen by matching the drawn line. -/
namespace StreetcarMainStreet
open Crayon

def line : Alignment := {
  start := some ⟨-73.82225106, 40.78591262⟩   -- Whitestone–14th Avenue
  bearing := 128.1465
  tracks := 2
  elements := [
    .tangent 17.422,
    .curve (-80) 0 49.779,   -- right 35.7°
    .tangent 116.230,
    .curve (-80) 0 15.740,   -- right 11.3°
    .tangent 38.161,
    .curve (-80) 0 17.500,   -- right 12.5°
    .tangent 53.784,
    .curve (-80) 0 14.591,   -- right 10.5°
    .tangent 98.061,
    .curve (-120) 4 10.877,   -- right 7.1°
    .tangent 200.041,
    .curve 100 5 10.514,   -- left 8.9°
    .tangent 363.192,
    .curve (-100) 12 26.899,   -- right 22.3°
    .tangent 20.484,
    .curve (-80) 0 16.062,   -- right 11.5°
    .tangent 84.895,
    .curve 80 0 33.222,   -- left 23.8°
    .tangent 17.836,
    .curve 80 0 18.941,   -- left 13.6°
    .tangent 146.091,
    .curve 120 4 10.682,   -- left 7.0°
    .tangent 181.235,
    .curve 150 4 10.740,   -- left 5.6°
    .tangent 244.785,
    .curve (-200) 5 11.493,   -- right 4.7°
    .tangent 180.188,
    .curve (-80) 0 17.966,   -- right 12.9°
    .tangent 240.150,
    .curve 100 5 10.948,   -- left 9.1°
    .tangent 215.049,
    .curve (-30) 0 17.675,   -- right 33.8°
    .tangent 2.281,
    .curve (-40) 0 18.648,   -- right 26.7°
    .tangent 285.811,
    .curve 25 0 40.154,   -- left 92.0°
    .tangent 138.332,
    .curve (-300) 4 9.757,   -- right 2.6°
    .tangent 429.773,
    .curve (-300) 5 12.580,   -- right 3.4°
    .tangent 434.295,
    .curve 120 4 10.630,   -- left 7.0°
    .tangent 120.434,
    .curve 120 5 10.382,   -- left 7.3°
    .tangent 136.620,
    .curve (-80) 0 16.148,   -- right 11.6°
    .tangent 27.392,
    .curve (-60) 0 18.007,   -- right 17.2°
    .tangent 54.756,
    .curve (-120) 5 11.903,   -- right 8.1°
    .tangent 389.427,
    .curve 80 0 18.691,   -- left 13.4°
    .tangent 355.175,
    .curve (-250) 5 10.774,   -- right 3.6°
    .tangent 82.957,
    .curve 120 5 11.803,   -- left 8.0°
    .tangent 117.161,
    .curve (-250) 5 12.903,   -- right 4.1°
    .tangent 134.623,
    .curve (-80) 0 17.487,   -- right 12.5°
    .tangent 504.365,
    .curve 800 5 12.460,   -- left 1.3°
    .tangent 93.055,
    .curve 100 5 11.329,   -- left 9.4°
    .tangent 28.726,
    .curve 80 0 20.611,   -- left 14.8°
    .tangent 2053.874,
    .curve (-60) 0 19.932,   -- right 19.0°
    .tangent 108.995,
    .curve (-150) 5 11.468,   -- right 6.3°
    .tangent 54.027,
    .curve 80 0 20.267,   -- left 14.5°
    .tangent 0.184,
    .curve (-80) 0 42.898,   -- right 30.7°
    .tangent 115.144,
    .curve (-80) 0 15.401,   -- right 11.0°
    .tangent 226.506,
    .curve 80 0 20.080,   -- left 14.4°
    .tangent 175.066]
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 2.5 },
  { ref := "B", outside := some 2, width := 2.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 40, platforms := sides, edgeGap := 1.4 }

def stations : List Station := [
  station "Whitestone–14th Avenue" ⟨-73.82169, 40.78526⟩,
  station "20th Avenue" ⟨-73.82220, 40.78168⟩,
  station "25th Avenue" ⟨-73.82494, 40.77650⟩,
  station "29th Avenue" ⟨-73.82656, 40.77217⟩,
  station "32nd Avenue" ⟨-73.82669, 40.76896⟩,
  station "35th Avenue" ⟨-73.82784, 40.76536⟩,
  station "Linden Place" ⟨-73.83007, 40.76332⟩,
  station "Roosevelt Avenue" ⟨-73.83014, 40.75956⟩,
  station "Sanford Avenue" ⟨-73.82879, 40.75666⟩,
  station "Franklin Avenue" ⟨-73.82781, 40.75425⟩,
  station "Elder Avenue" ⟨-73.82575, 40.75069⟩,
  station "Booth Memorial Avenue" ⟨-73.82614, 40.74635⟩,
  station "Horace Harding Expressway" ⟨-73.82551, 40.74265⟩,
  station "Reeves Avenue" ⟨-73.82489, 40.73948⟩,
  station "Melbourne Avenue" ⟨-73.82538, 40.73432⟩,
  station "Jewel Avenue" ⟨-73.82351, 40.73000⟩,
  station "73rd Avenue" ⟨-73.82079, 40.72466⟩,
  station "77th Avenue" ⟨-73.81909, 40.72132⟩,
  station "Union Turnpike" ⟨-73.81724, 40.71770⟩,
  station "82nd Drive" ⟨-73.81673, 40.71344⟩,
  station "Briarwood" ⟨-73.81909, 40.70961⟩]

def crayon : Crayon := {
  dir := "crayons/streetcar-main-street"
  output := "streetcar_main_street.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .tram
  stations
  trackSpacing := 3.2
  origin := ⟨-73.82225106, 40.78591262⟩   -- the start
  view := "13.6/40.7477/-73.8241"
  level := .surface
  replaced := fun _ _ _ => []
}

end StreetcarMainStreet
