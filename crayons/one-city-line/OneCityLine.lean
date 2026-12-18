import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the 1 to the
city line, on from Van Cortlandt Park–242nd Street up Broadway on a new el to the Yonkers
border. 2.5 km elevated on the map, $200 million.

It carries on from the ends of the 1's two station tracks (1 and 4) north of Van Cortlandt
Park–242nd Street, on their line along the west edge of the park, over the Henry Hudson
Parkway, curves left onto Broadway and runs straight up it to a terminal at the city line.
Laid out by `crayon plan` along the map's line (within 40 m of it).

The map does not name the new stations; the names here are the streets at its dots:
250th Street, 256th Street, City Line–263rd Street.

Choices made without asking: elevated all the way, as the 1 is at 242nd Street; the first
stop 150 m north of the map's dot, so the platforms are clear of the curve onto Broadway;
side platforms of 157 m (515 ft, the IRT's length); 60 m of tail track past the terminal. -/
namespace OneCityLine
open Crayon

def line : Alignment := {
  heading := some 22   -- north-north-east, along the station tracks
  tracks := 2
  ties := {
    start := [
      (2, { way := 813505715, node := some ⟨-73.8983123, 40.8899006⟩ }),   -- the reference: track 1 (the west one), its north end
      (1, { way := 813505704 })]                                           -- track 4 beside it
  }
  elements := [
    .tangent 334.174,          -- on along the park's edge, over the Henry Hudson Parkway
    .curve 400 40 103.647,     -- left, onto Broadway
    .tangent 1806.838]         -- up Broadway: 250th Street, 256th Street, the city line
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.0 },
  { ref := "B", outside := some 2, width := 4.0 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 157, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "250th Street" ⟨-73.89645, 40.8960⟩,
  station "256th Street" ⟨-73.89645, 40.9023⟩,
  station "City Line–263rd Street" ⟨-73.89645, 40.9093⟩]

def crayon : Crayon := {
  dir := "crayons/one-city-line"
  output := "one_city_line.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  trackSpacing := 7.0   -- the station tracks at the tie, as mapped
  origin := ⟨-73.8983123, 40.8899006⟩   -- the start tie node
  view := "14.6/40.900/-73.897"
  level := .bridge
  replaced := fun _ _ _ => []
}

end OneCityLine
