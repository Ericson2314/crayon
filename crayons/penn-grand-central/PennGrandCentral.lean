import Crayon.Spec
/-! The proposal: through-run from Penn Station to Grand Central's lower level (the old
Metro-North one, not Grand Central Madison). Two of Penn's five south tracks, 2 and 3 (the
adjacent pair; 1 and 2 have a platform between them), which today end at 8th Avenue, carry
on east under the south side of the station, then turn north-east under Park Avenue and
come into the south ends of lower-level tracks 106 and 107. -/
namespace PennGrandCentral
open Crayon

def link : Alignment := {
  heading := some 119   -- east-south-east along the station tracks
  tracks := 2
  ties := {
    start := [
      (1, { way := 571475143, node := some ⟨-73.9923030, 40.7493296⟩ }),   -- the reference: track 2's east end, at 8th Avenue
      (2, { way := 571475141, reportOnly := true })]                        -- track 3 beside it (the pair is 4.6 m apart here, 3.9 m at Grand Central)
    «end» := [
      (1, { way := 804049798, node := some ⟨-73.9768325, 40.7530128⟩ }),   -- onto lower-level track 106 at its south end
      (2, { way := 759944985 })]                                            -- track 107 beside it
  }
  elements := [
    .tangent .fit,             -- on east under the station's south side (fit: length so the curve lands on the terminal tracks' line)
    .curve 400 100 .fit,       -- the turn north-east under Park Avenue (fit: arc from the bearings)
    .tangent .fit]             -- up Park Avenue into the terminal (fit: length to the tie)
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/penn-grand-central"
  output := "penn_grand_central.geojson"
  alignments := [("link", link)]
  main := "link"
  trackSpacing := 3.88   -- lower-level tracks 106 and 107, as mapped
  origin := ⟨-73.9923030, 40.7493296⟩   -- the start tie node
  view := "14.6/40.7515/-73.983"
  level := .tunnel
  replaced
}

end PennGrandCentral
