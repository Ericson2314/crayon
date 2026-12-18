import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 7 to
Hoboken. From the end of the 7's tail tracks under 11th Avenue the line carries on south
under 11th Avenue, turns west under the Hudson, comes
round under the north end of Hoboken and runs south under the blocks between Hudson Street and
the waterfront (14th Street, 4th Street), then swings west onto the PATH tracks at the east
end of their Hoboken Terminal station, and the 7 takes over PATH's Hoboken–Newport–Exchange
Place service.

Laid out by `crayon plan` along a line drawn from the plan's map (their line ignores which way
PATH's Hoboken station faces: its tracks end at bumpers at the east end, so the line comes
down the Hoboken waterfront and turns west into it, not down Bloomfield Street).

No station at 11th Avenue and 24th Street, where the plan has one shared with the L to
Secaucus: the two lines meet there going opposite ways (the 7 from the north, the L from the
south, both turning west), so a shared station would need them on separate levels crossing in
the station, too hard for what it gives. They pass without a stop; their tunnels cross twice,
by the Manhattan shore and under north Hoboken, one beneath the other, never at grade and on no
shared track.

Choices made without asking: the stations' names (the map does not label new stations);
side platforms of 171 m, an 11-car 7 train; the Hoboken stops at 14th and 4th Streets, as
the map's dots are; the curve round the north end of Hoboken is tight (150 m) and the one
into PATH tighter (110 m), as PATH's own are; the map's extra 7 stop at 10th Avenue and 41st
Street is on the existing line and is not drawn. PATH's platforms are shorter than a 7
train; lengthening them is not drawn. -/
namespace SevenHoboken
open Crayon

def line : Alignment := {
  heading := some 209   -- south-west down 11th Avenue
  tracks := 2
  ties := {
    start := [
      (1, { way := 815757674, node := some ⟨-74.0029385, 40.7546139⟩ }),   -- the reference: tail track 1, under 11th Avenue
      (2, { way := 176078835, reportOnly := true })]                        -- tail track 2 beside it
    «end» := [
      (1, { way := 787399948, node := some ⟨-74.029288, 40.7356171⟩ }),    -- onto PATH's north track in Hoboken Terminal station
      (2, { way := 787399947, reportOnly := true })]                         -- and the south one (the station's tracks are mapped 1 m apart)
  }
  elements := [
    .tangent 90.309,
    .curve 3000 43 0.756,       -- the tail tracks' slight bend
    .tangent 611.959,           -- down 11th Avenue, no stop (see the module comment)
    .curve (-200) 40 338.267,   -- right, west under the Hudson
    .tangent 1255.282,          -- under the Hudson
    .curve 150 40 308.772,      -- left, round under the north end of Hoboken
    .tangent 1990,              -- south: 14th Street, 4th Street
    .curve (-110) 40 46.4,      -- right, south-west towards Hoboken Terminal
    .tangent .fit,              -- (fit: length so the curve lands on PATH)
    .curve (-110) 40 .fit,      -- right, west onto PATH's line (fit: arc from the bearings)
    .tangent .fit]              -- onto PATH's tracks (fit: length to the tie)
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def station (name : String) (near : LonLat) (groupedWith : List LonLat := []) : Station :=
  { name, on := "line", near, length := 171, platforms := sides, edgeGap := 1.6, groupedWith }

def stations : List Station := [
  station "14th Street" ⟨-74.0252, 40.7528⟩,
  station "4th Street" ⟨-74.0259, 40.7418⟩]

def crayon : Crayon := {
  dir := "crayons/seven-hoboken"
  output := "seven_hoboken.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 3.9
  origin := ⟨-74.0029385, 40.7546139⟩   -- the start tie node
  view := "14/40.748/-74.016"
  level := .tunnel
  replaced := fun _ _ _ => []
}

end SevenHoboken
