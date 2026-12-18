import Crayon.Spec
/-! A Better Billion (NYU Marron Institute, 2026), third decade: the Second Avenue Subway
Phase 4, south from Houston Street under Chrystie Street and the Bowery to Chatham Square,
then west onto the BMT Nassau Street Line south of Chambers Street, whose Fulton Street and
Broad Street stations it takes over (the plan extends their platforms).

It starts where `second-avenue-phase-3`'s tracks end south of Houston Street, on their line
(Phase 3 is a proposal, not in OSM, so the start is free: a point and a bearing), eases onto
Chrystie Street, runs under it past Grand Street, bends right under the Bowery to Chatham
Square and right again towards Chambers Street, and turns left onto the Nassau Street Line's
tracks where they come out of Chambers Street station; the last straight and curve are solved
by the fit onto them. Laid out by `crayon plan` on a simplified copy of the plan's line
(its wiggles round Chatham Square taken out).

Choices made without asking: side platforms of 183 m (600 ft); curves of 300 m radius round
the Bowery (600 m off Second Avenue); Chatham Square moved 350 m north-east of the plan's
point, onto the straight under the Bowery at Canal Street, since the plan puts it on the
bend, and Grand Street 50 m north, clear of the curve below it; the Fulton Street and Broad
Street platform extensions not drawn; the Nassau Street Line kept as it is (the J and Z still
reach Chambers Street; what they do south of it is left to the operator). The Nassau Street
Line's track 1 is mapped on another level and only reported. -/
namespace SecondAvenuePhase4
open Crayon

def line : Alignment := {
  bufferAtStart := some false   -- carries on from Phase 3
  start := some ⟨-73.9914475, 40.7227050⟩   -- the end of Phase 3's tracks, south of Houston Street
  bearing := 208.4745                       -- down Second Avenue's line, as Phase 3 leaves it
  tracks := 2
  ties := {
    «end» := [
      (2, { way := 1547292481, node := some ⟨-74.0063921, 40.7112678⟩ }),   -- the reference: Nassau Street Line track 2, south of Chambers Street
      (1, { way := 817986692, reportOnly := true })]                        -- track 1 beside it
  }
  elements := [
    .tangent 74.496,
    .curve 600 60 30.766,       -- left, onto Chrystie Street
    .tangent 455.2,             -- under Chrystie Street: Grand Street
    .curve (-300) 40 104.181,   -- right, under the Bowery
    .tangent 282.119,           -- Chatham Square
    .curve (-300) 40 103.569,   -- right, towards Chambers Street
    .tangent .fit,
    .curve 300 40 .fit,         -- left, onto the Nassau Street Line
    .tangent .fit]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 183, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Grand Street" ⟨-73.993557, 40.718742⟩,
  station "Chatham Square" ⟨-73.995918, 40.715466⟩]

def crayon : Crayon := {
  dir := "crayons/second-avenue-phase-4"
  output := "second_avenue_phase_4.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9   -- as Phase 3's
  origin := ⟨-73.9914475, 40.7227050⟩   -- the start
  view := "14.6/40.716/-73.998"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end SecondAvenuePhase4
