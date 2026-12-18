import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the
Bergenline subway, 19 km in tunnel down the spine of Hudson County. From Fort Lee (Main
Street, a transfer to the George Washington Bridge line) it runs south-south-west in one
long straight under Anderson Avenue's line through Cliffside Park and Fairview and then
under Bergenline Avenue through North Bergen, West New York and Union City (79th, 70th, 60th,
48th and 32nd Streets), swings west to Summit Avenue (the L to Secaucus), runs down Summit
Avenue through Jersey City Heights to Journal Square (PATH), and on by Montgomery Street and
Grand Street to Liberty State Park (the Hudson-Bergen Light Rail).

Laid out by `crayon plan` along a line drawn through the map's stations; the long straight
keeps within about 150 m of Anderson and Bergenline Avenues.

Choices made without asking: the stations' names and exact places (the map does not label
new stations); a free start with 100 m of tail track north of Fort Lee; Liberty State Park a
terminal under the light rail's station; side platforms of 183 m. -/
namespace Bergenline
open Crayon

def line : Alignment := {
  start := some ⟨-73.96933, 40.85277⟩   -- tail tracks north of Main Street, Fort Lee
  bearing := 209.6
  tracks := 2
  elements := [
    .tangent 10907.693,         -- Fort Lee, Anderson Avenue, Cliffside Park, Fairview; Bergenline Avenue: 79th, 70th, 60th, 48th, 32nd Streets
    .curve (-600) 60 155.676,   -- right, towards Summit Avenue
    .tangent 492.516,
    .curve 600 60 174.031,      -- left, onto Summit Avenue
    .tangent 3767.717,          -- Summit Avenue, Manhattan Avenue, Journal Square
    .curve 600 60 103.912,
    .tangent 373.880,           -- Montgomery Street
    .curve 600 60 327.978,      -- left, towards Liberty State Park
    .tangent 1481.486]          -- Grand Street, Liberty State Park, and the tail tracks
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6, groupedWith }

def stations : List Station := [
  station "Fort Lee–Main Street" ⟨-73.9705, 40.8512⟩ [⟨-73.9685, 40.8548⟩],   -- the GWB line's Fort Lee–Lemoine Avenue
  station "Anderson Avenue" ⟨-73.9830, 40.8370⟩,
  station "Cliffside Park" ⟨-73.9908, 40.8215⟩,
  station "Fairview" ⟨-74.0008, 40.8102⟩,
  station "79th Street" ⟨-74.0066, 40.8018⟩,
  station "70th Street" ⟨-74.0109, 40.7962⟩,
  station "60th Street" ⟨-74.0163, 40.7889⟩,
  station "48th Street" ⟨-74.0219, 40.7815⟩,
  station "32nd Street" ⟨-74.0293, 40.7721⟩,
  station "Summit Avenue" ⟨-74.0439, 40.7582⟩ [⟨-74.0439, 40.7582⟩],   -- the L's
  station "Manhattan Avenue" ⟨-74.0540, 40.7438⟩,
  station "Journal Square" ⟨-74.0605, 40.7340⟩,
  station "Montgomery Street" ⟨-74.0641, 40.7275⟩,
  station "Grand Street" ⟨-74.0610, 40.7165⟩,
  station "Liberty State Park" ⟨-74.0575, 40.7108⟩]

def crayon : Crayon := {
  dir := "crayons/bergenline"
  output := "bergenline.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-73.96933, 40.85277⟩   -- the start
  view := "12.4/40.78/-74.02"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end Bergenline
