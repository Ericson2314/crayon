import Crayon.Spec
/-! The proposal: the Staten Island Railway carried on from Tottenville over the Arthur Kill to
Perth Amboy, New Jersey, the crossing the Tottenville–Perth Amboy ferry made until 1963. The two
running tracks go on through Tottenville's island platform, which becomes a through station, and
out over the Kill on a new bridge, turning west onto the line of Smith Street, Perth Amboy's main
street, from the foot of which the ferry ran; they land at the waterfront, go into a tunnel under
Smith Street up the bluff, and end in a two-track terminal under Smith Street at NJ Transit's
Perth Amboy station on the North Jersey Coast Line, which crosses Smith Street on its embankment
there: a transfer to the Coast Line's trains to Newark and New York and to the Shore. About 2 km.

The crossing: the Kill here, at its mouth on Raritan Bay, is about 750 m wide and is the ship
channel to the refineries and terminals up the Kill (the Outerbridge Crossing just north clears
41 m). A fixed bridge that high would need well over a kilometre of grade on each side, and
Tottenville's platforms are 80 m from the water; so a vertical-lift bridge, as the Arthur Kill
Vertical Lift Bridge up the Kill is (11 m closed, 41 m raised), its approach rising from the end
of the platforms over the water. The Perth Amboy side lands low at the waterfront and climbs the
bluff in the tunnel.

Laid out by hand: the tracks' straight through Tottenville's platform, carried on over the water
at its bearing, one curve (radius 700 m) onto Smith Street's line, and Smith Street's straight to
the terminal.

Choices made without asking:
- A terminal with a transfer, not a connection onto the Coast Line. The SIR is rapid transit:
  600 V third rail, NYC subway cars (R44, R211S), run under an FRA waiver as a line cut off from
  the general railway system; through-running onto NJ Transit would need FRA-compliant stock,
  overhead or dual power, and a share of the Coast Line's two tracks. A terminal under Smith
  Street keeps it a subway and the transfer short.
- No intermediate stop: downtown Perth Amboy is within 600 m of the terminal, and Tottenville
  is the stop on the Staten Island side.
- Mapped as subway, as the SIR is in OpenStreetMap.
- The terminal: an island platform as at Tottenville, 120 m (Tottenville's, four cars), the tracks
  ending in buffer stops just short of the Coast Line's embankment.
- Tottenville's storage tracks stay as they are, beside the through tracks. -/
namespace TottenvillePerthAmboy
open Crayon

def line : Alignment := {
  heading := some 228   -- south-west out of Tottenville, as the platform tracks run
  tracks := 2
  ties := {
    start := [
      (1, { way := 675723746, node := some ⟨-74.2525387, 40.5124215⟩ }),   -- the reference: SIR track 2's end, at the platform's end
      (2, { way := 821995153, reportOnly := true })]                                           -- SIR track 1 beside it (to the left, on the island's far side)
  }
  elements := [
    .tangent 503,               -- on from the platform, out over the Kill at the platform's bearing
    .curve (-700) 60 700.5,     -- right, across the channel onto Smith Street's line
    .tangent 625]               -- the Perth Amboy waterfront, and under Smith Street to the terminal
  levels := [
    (⟨-74.25296, 40.51212⟩, .bridge),    -- the approach viaduct, rising from the platform's end
    (⟨-74.26230, 40.50705⟩, .surface),   -- the Perth Amboy shore, at the foot of Smith Street
    (⟨-74.26330, 40.50740⟩, .tunnel)]    -- the portal, up the bluff under Smith Street
}

def perthAmboy : Station := {
  name := "Perth Amboy"
  on := "line"
  near := ⟨-74.27193, 40.50978⟩   -- under Smith Street, its west end at the Coast Line's embankment
  length := 120
  platforms := [{ ref := "A", between := some (1, 2), width := 5.0 }]
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat := []

def crayon : Crayon := {
  dir := "crayons/tottenville-perth-amboy"
  output := "tottenville_perth_amboy.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with NJ Transit's Perth Amboy platforms
  stations := [perthAmboy]
  trackSpacing := 6.78   -- SIR tracks 2 and 1 either side of Tottenville's island, as mapped
  origin := ⟨-74.2525387, 40.5124215⟩   -- the start tie node
  view := "14.6/40.509/-74.262"
  level := .surface
  replaced
}

end TottenvillePerthAmboy
