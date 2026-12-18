import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): Canarsie,
2.3 km: the L train on from Canarsie–Rockaway Parkway down Rockaway Parkway to Canarsie Pier.

The terminal's two tracks end at their bumpers just short of Rockaway Parkway, heading
south-west with the island platform between them; the tracks carry on through the bumpers,
down into tunnel, curve left under the block beyond and onto Rockaway Parkway's line, and run
under it to the pier by the Belt Parkway. Laid out by `crayon plan` along the street (within
9 m of it). Three stations, as the map's dots: Avenue L, Seaview Avenue and Canarsie Pier.

Choices made without asking: the map's dots are unnamed, so the stations are named for the
cross streets nearest them; the tracks keep the terminal's spacing (11.4 m), with island
platforms between them, 183 m long; the curve off the terminal (160 m) is under the houses on
the south-west side of Rockaway Parkway, since the bumpers are too close to the street to turn
onto it; Avenue L is set about 60 m south-east of the cross street, off the curve; 100 m of
tail track past Canarsie Pier. -/
namespace CanarsiePier
open Crayon

def line : Alignment := {
  heading := some 205   -- south-west, through the bumpers
  tracks := 2
  ties := {
    start := [
      (2, { way := 813230935, node := some ⟨-73.9022053, 40.6459614⟩ }),   -- the reference: Canarsie Line track 2, at its bumper
      (1, { way := 813230934, reportOnly := true })]                        -- track 1 beside it, across the island platform (11.4 m; mapped 0.4° off parallel)
  }
  elements := [
    .tangent 26.725,
    .curve 160 40 157.236,      -- left, under the block onto Rockaway Parkway's line
    .tangent 579.303,           -- Avenue L
    .curve (-600) 59 0.897,     -- right, onto Rockaway Parkway
    .tangent 1446.467]          -- Seaview Avenue, Canarsie Pier, and the tail tracks
  levels := [(⟨-73.90262, 40.64520⟩, .tunnel)]   -- the portal, on the curve off the terminal
}

/-- an island platform, as at the terminal -/
def island : List Platform := [{ ref := "A", between := some (1, 2), width := 8.2 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := island, edgeGap := 1.6 }

def stations : List Station := [
  station "Avenue L" ⟨-73.8949, 40.6384⟩,
  station "Seaview Avenue" ⟨-73.8896, 40.6338⟩,
  station "Canarsie Pier" ⟨-73.8866, 40.6310⟩]

def crayon : Crayon := {
  dir := "crayons/canarsie-pier"
  output := "canarsie_pier.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 11.4   -- tracks 1 and 2 at the terminal, as mapped
  origin := ⟨-73.9022053, 40.6459614⟩   -- the start tie node
  view := "14.6/40.638/-73.895"
  level := .surface   -- the terminal is at grade
  replaced := fun _ _ _ => []
}

end CanarsiePier
