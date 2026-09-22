import Crayon.Spec
/-! The proposal: the Grand Central Madison–Union Square–Hoboken link of the through-running
plan. From the ends of Grand Central Madison's lower-level tail tracks (302 and 303, at 37th
Street under Park Avenue) a tunnel runs on south under Park Avenue South to Union Square,
swings west under 4th Street to West 4th Street, then under the Village and the Hudson to a
station beneath Hoboken Terminal, and rises in the terminal's approach onto the Morris &
Essex tracks 3 and 1 short of the Bergen tunnels, so Morris & Essex trains run through to
Manhattan and Long Island.

Choices made without asking: Union Square is under Park Avenue South at 16th Street, a
level apart from the Staten Island link's stop; West 4th Street is under the subway station
at 6th Avenue; the Hoboken stop is under the terminal's platform tracks; the ramp up to the
surface is in the approach between the terminal and the tunnel portal. -/
namespace GcmHoboken
open Crayon

def link : Alignment := {
  heading := some 209   -- south-south-west off the tail tracks (the ways are mapped the other way)
  tracks := 2
  ties := {
    start := [
      (1, { way := 804070048, node := some ⟨-73.97949, 40.749791⟩ }),   -- the reference: lower-level tail track 302's end
      (2, { way := 804070046, reportOnly := true })]                     -- tail track 303 (mapped well apart from it)
    «end» := [
      (1, { way := 340951427, node := some ⟨-74.047067, 40.737056⟩ }),   -- onto Morris & Essex track 3 in the Hoboken approach, short of the portal
      (2, { way := 214528389 })]                                          -- track 1 beside it
  }
  elements := [
    .tangent 723.903,           -- south under Park Avenue
    .curve (-1500) 60 8.068,    -- a nudge right onto Park Avenue South's line
    .tangent 1245.457,          -- under Park Avenue South; Union Square
    .curve (-350) 60 337.673,   -- right, west under 4th Street
    .tangent .fit,              -- under 4th Street and the Hudson; West 4th Street, Hoboken (fit: length so the curve lands on the Morris & Essex line)
    .curve (-600) 60 .fit,      -- right onto the Morris & Essex line (fit: arc from the bearings)
    .tangent .fit]              -- onto track 3 (fit: length to the tie)
  levels := [(⟨-74.0405, 40.7357⟩, .surface)]   -- up into the open in the terminal approach
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 5.0 },
  { ref := "B", outside := some 2, width := 5.0 }]

def unionSquare : Station := {
  name := "Union Square"
  on := "link"
  near := ⟨-73.9908, 40.7352⟩   -- under Park Avenue South at 16th Street
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def west4St : Station := {
  name := "West 4 St"
  on := "link"
  near := ⟨-74.0003, 40.7322⟩   -- under the subway station at 6th Avenue
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def hoboken : Station := {
  name := "Hoboken"
  on := "link"
  near := ⟨-74.0300, 40.7348⟩   -- under the terminal's platform tracks
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/gcm-hoboken"
  output := "gcm_hoboken.geojson"
  alignments := [("link", link)]
  main := "link"
  stations := [unionSquare, west4St, hoboken]
  trackSpacing := 4.29   -- Morris & Essex tracks 3 to 1 at the tie, as mapped
  origin := ⟨-73.97949, 40.749791⟩   -- the start tie node
  view := "13.4/40.738/-74.005"
  level := .tunnel
  replaced
}

end GcmHoboken
