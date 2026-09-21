import Crayon.Spec
/-! The proposal: through-run from Penn Station to Grand Central's lower level (the old
Metro-North one, not Grand Central Madison). Two of Penn's south tracks, 3 and 4, carry on
east past 7th Avenue as today, then turn north-east under Park Avenue and come into the
south ends of lower-level tracks 106 and 107. -/
namespace PennGrandCentral
open Crayon

def link : Alignment := {
  heading := some 119   -- east-south-east along the station tracks (the way for track 4 is mapped the other way)
  tracks := 2
  ties := {
    start := [
      (1, { way := 571475102, node := some ⟨-73.9893109, 40.7495482⟩ }),   -- the reference: track 3, where its eastward way begins
      (2, { way := 571475070, reportOnly := true })]                        -- track 4 (its mapped line splays 6 m off track 3's here)
    «end» := [
      (1, { way := 804049798, node := some ⟨-73.9768325, 40.7530128⟩ }),   -- onto lower-level track 106 at its south end
      (2, { way := 759944985 })]                                            -- track 107 beside it
  }
  elements := [
    .tangent .fit,             -- on east from the throat (fit: length so the curve lands on the terminal tracks' line)
    .curve 400 100 .fit,       -- the turn north-east under Park Avenue (fit: arc from the bearings)
    .tangent .fit]             -- up Park Avenue into the terminal (fit: length to the tie)
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/penn-grand-central"
  output := "penn_grand_central.geojson"
  alignments := [("link", link)]
  main := "link"
  trackSpacing := 3.95
  origin := ⟨-73.9893109, 40.7495482⟩   -- the start tie node
  view := "14.6/40.7515/-73.983"
  tunnel := true
  replaced
}

end PennGrandCentral
