import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): Nostrand,
6.2 km: the 2 train on from Flatbush Avenue–Brooklyn College, south under Nostrand Avenue to
Sheepshead Bay and across the head of the bay to Kingsborough Community College in Manhattan
Beach.

The IRT Nostrand Avenue Line's two tracks carry on through the bumpers south of Flatbush
Avenue–Brooklyn College, under the Bay Ridge Branch (the IBX), and down Nostrand Avenue to
Emmons Avenue, then curve left under the head of Sheepshead Bay to a terminal at Oriental
Boulevard by the college. Laid out by `crayon plan` along the street (within 7 m of its
centreline; the line keeps one straight from Avenue I to Emmons Avenue, so it strays up to
13 m to the west of the street's middle in places). Eight stations, as the map's dots.

Choices made without asking: the map's dots are unnamed, so the stations are named for the
cross streets nearest them (from the south end of the map's dots: Avenue I, Avenue K, Kings
Highway (between Avenue M and Kings Highway), Avenue Q, Avenue U (the tram there), Avenue X,
Neck Road and Kingsborough Community College); Avenue I is set about 100 m north of the cross
street so its platforms stand on the straight before Nostrand Avenue's bend there; side
platforms of 157 m (ten 51-ft IRT cars); 160 m of tail track past Kingsborough. -/
namespace NostrandSheepshead
open Crayon

def line : Alignment := {
  heading := some 175   -- south, through the bumpers
  tracks := 2
  ties := {
    start := [
      (1, { way := 819265230, node := some ⟨-73.9476186, 40.6321880⟩ }),   -- the reference: tail track 2, at its bumper
      (2, { way := 819265228 })]                                            -- tail track 3 beside it (3.7 m)
  }
  elements := [
    .tangent 357.596,           -- under the Bay Ridge Branch: Avenue I
    .curve 600 38 0.585,        -- left, with Nostrand Avenue
    .tangent 4921.923,          -- under Nostrand Avenue: Avenue K to Neck Road
    .curve 300 40 51.794,       -- left at Emmons Avenue, under the head of Sheepshead Bay
    .tangent 705.583]           -- Kingsborough Community College, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Avenue I" ⟨-73.9474, 40.6302⟩,
  station "Avenue K" ⟨-73.9463, 40.6243⟩,
  station "Kings Highway" ⟨-73.9451, 40.6180⟩,
  station "Avenue Q" ⟨-73.9435, 40.6098⟩,
  station "Avenue U" ⟨-73.9420, 40.6012⟩,
  station "Avenue X" ⟨-73.9407, 40.5950⟩,
  station "Neck Road" ⟨-73.9391, 40.5880⟩,
  station "Kingsborough Community College" ⟨-73.9362, 40.5800⟩]

def crayon : Crayon := {
  dir := "crayons/nostrand-sheepshead"
  output := "nostrand_sheepshead.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.7   -- tail tracks 2 and 3 at the tie, as mapped
  origin := ⟨-73.9476186, 40.6321880⟩   -- the start tie node
  view := "13.4/40.606/-73.943"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end NostrandSheepshead
