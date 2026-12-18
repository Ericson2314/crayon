import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): Gateway
Center, 1.3 km: the 3 train on from New Lots Avenue south to the Gateway Center mall.

The 3's two tracks run on past New Lots Avenue's platforms and curve south-east down into
Livonia Yard. The extension carries them straight on from where the curve ends, on a viaduct
over the yard's throat, south-south-east across Linden Boulevard and Flatlands Avenue to the
west side of Gateway Center by Erskine Street; the yard's ladder is reached off the extension's
tracks there. One straight from the tie, which passes within 20 m of the map's three dots: Linden
Boulevard, Flatlands Avenue and Gateway Center.

Choices made without asking: the map's dots are unnamed, so the stations are named for the
cross streets (and the mall); Alon's map draws three dots on this extension where the cost
label suggests two stations, and the three are kept; the line stays elevated, as the 3 is at
New Lots Avenue, over the yard and the industrial blocks south of it (the plan's cost, about
$230 million a kilometre, is the plan's tunnel rate, so it may have meant a tunnel; a tunnel
from the viaduct would need its ramp in the yard); side platforms of 157 m (ten 51-ft IRT
cars); 120 m of tail track past Gateway Center. -/
namespace GatewayCenter
open Crayon

def line : Alignment := {
  heading := some 150   -- south-south-east, down the yard lead
  tracks := 2
  ties := {
    start := [
      (1, { way := 801778944, node := some ⟨-73.8805295, 40.6659768⟩ }),   -- the reference: track 1, where the yard lead's curve ends
      (2, { way := 801778945 })]                                            -- track 4 beside it (4.7 m)
  }
  elements := [
    .tangent 1741.853]          -- Linden Boulevard, Flatlands Avenue, Gateway Center, and the tail tracks
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Linden Boulevard" ⟨-73.8786, 40.6632⟩,
  station "Flatlands Avenue" ⟨-73.8743, 40.6577⟩,
  station "Gateway Center" ⟨-73.8713, 40.6532⟩]

def crayon : Crayon := {
  dir := "crayons/gateway-center"
  output := "gateway_center.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 4.66   -- tracks 1 and 4 at the tie, as mapped
  origin := ⟨-73.8805295, 40.6659768⟩   -- the start tie node
  view := "15/40.659/-73.876"
  level := .bridge
  replaced := fun _ _ _ => []
}

end GatewayCenter
