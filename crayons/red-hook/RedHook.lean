import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): 1 to Red
Hook, 4 km: the 1 train on from South Ferry under the harbour to Red Hook.

The 1's two tracks carry on through the bumpers at the end of the (2009) South Ferry station,
south-east under the Battery Maritime Building, then curve right under the mouth of the East
River and Buttermilk Channel, landing under the Columbia Street waterfront, and run south past
the Red Hook Houses to a terminal at Bay Street by Red Hook Park. Laid out by `crayon plan`
along a line through the map's three dots (within 3 m of it).

Choices made without asking: the map's dots are unnamed, so the stations are named for the
streets nearest them (Columbia Street, by Degraw Street; Lorraine Street, by the Red Hook
Houses; Bay Street); the map's line is georeferenced from the map's existing stations, to
within about 150 m; the curves are chosen (600, 400 and 300 m) to keep the platforms on
straights; side platforms of 157 m (ten 51-ft IRT cars); 120 m of tail track past Bay
Street. -/
namespace RedHook
open Crayon

def line : Alignment := {
  heading := some 128   -- south-east, through the bumpers
  tracks := 2
  ties := {
    start := [
      (1, { way := 483762093, node := some ⟨-74.0131066, 40.7016497⟩ }),   -- the reference: South Ferry track 1A, at its bumper
      (2, { way := 552726212, reportOnly := true })]                        -- track 4A beside it (mapped 0.6° off parallel)
  }
  elements := [
    .tangent 154.404,
    .curve (-600) 60 151.173,   -- right, under the mouth of the East River
    .tangent 1242.198,          -- under the harbour
    .curve (-400) 40 280.189,   -- right, landing under the Columbia Street waterfront
    .tangent 1265.316,          -- Columbia Street, Lorraine Street
    .curve (-300) 40 115.922,   -- right, towards Red Hook Park
    .tangent 459.451]           -- Bay Street, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Columbia Street" ⟨-74.0017, 40.6846⟩,
  station "Lorraine Street" ⟨-74.0042, 40.6767⟩,
  station "Bay Street" ⟨-74.0086, 40.6717⟩]

def crayon : Crayon := {
  dir := "crayons/red-hook"
  output := "red_hook.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 5.9   -- tracks 1A and 4A at the tie, as mapped
  origin := ⟨-74.0131066, 40.7016497⟩   -- the start tie node
  view := "14/40.687/-74.006"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end RedHook
