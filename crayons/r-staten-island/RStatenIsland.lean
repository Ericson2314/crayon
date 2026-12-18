import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): R to Staten
Island, 5 km: the R train on from Bay Ridge–95th Street under the Narrows to Grasmere on the
Staten Island Railway.

The R's two tracks carry on through the bumpers south of Bay Ridge–95th Street, curve right
under Fort Hamilton, and cross under the Narrows beside the Verrazzano-Narrows Bridge, landing
at Fort Wadsworth; then south-west under Bay Street and Hylan Boulevard, and west to a
terminal under the Staten Island Railway's Grasmere station. Laid out by `crayon plan` along
the map's line (within 4 m of it); three stations, as the map's dots.

Choices made without asking: the map's dots are unnamed, so the stations are named for what is
nearest them: Fort Wadsworth (Bay Street at School Road, the fort's gate), Hylan Boulevard
(between Lily Pond Avenue and Steuben Street) and Grasmere; Hylan Boulevard is set about 140 m
north-east of the map's dot so its platforms stand on the straight; the line ends at Grasmere
in a terminal beneath the Staten Island Railway (a transfer) rather than joining it, since the
map's line ends there; side platforms of 183 m (600 ft, the R's ten 60-ft cars), as at Bay
Ridge; 80 m of tail track past Grasmere. -/
namespace RStatenIsland
open Crayon

def line : Alignment := {
  heading := some 197   -- south-south-west, through the bumpers
  tracks := 2
  ties := {
    start := [
      (1, { way := 817936181, node := some ⟨-74.0311969, 40.6159509⟩ }),   -- the reference: Fourth Avenue Line track 1, at its bumper
      (2, { way := 46340163 })]                                             -- track 2 beside it (7.6 m)
  }
  elements := [
    .tangent 80.492,
    .curve (-500) 40 463.399,   -- right, under Fort Hamilton
    .tangent 2358.256,          -- under the Narrows: Fort Wadsworth
    .curve 800 60 238.796,      -- left, under Bay Street
    .tangent 470.704,           -- Hylan Boulevard
    .curve (-400) 40 343.808,   -- right, west towards Grasmere
    .tangent 724.250]           -- Grasmere, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Fort Wadsworth" ⟨-74.0597, 40.6071⟩,
  station "Hylan Boulevard" ⟨-74.0698, 40.6032⟩,
  station "Grasmere" ⟨-74.0815, 40.6035⟩]

def crayon : Crayon := {
  dir := "crayons/r-staten-island"
  output := "r_staten_island.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.6   -- tracks 1 and 2 at the tie, as mapped
  origin := ⟨-74.0311969, 40.6159509⟩   -- the start tie node
  view := "13.8/40.609/-74.057"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end RStatenIsland
