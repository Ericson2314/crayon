import Crayon.Spec
/-! The idea: the Staten Island Railway's Richmond County Bank Ballpark station, on the short
stub of the old North Shore Branch just west of St. George (closed since 2010; an island
platform with track on one side only, the other trackway empty), double-tracked, and the line
carried on over a new bridge across the Kill Van Kull to Constable Hook in Bayonne, along
Bayonne's industrial railway and onto the Hudson-Bergen Light Rail's Bayonne branch south of
22nd Street. In Alon Levy's plan (the `assume-normal-costs` group) the 7 takes that branch over
by a Jersey City subway from Exchange Place; with this bridge, the Staten Island Railway and
`tottenville-perth-amboy` (over the Arthur Kill), it could then run from Perth Amboy to
Flushing. The catch is the loading gauge: the 7 is IRT, narrow cars, and the Staten Island
Railway runs B Division cars, so through service needs gap fillers at one line's platforms or
a decision on one gauge for both.

Staten Island. The existing single track out of the St. George throat (way 796577952, off the
switch that splits it to the wye and yard track 12) stays as far as the ballpark station's
south end; there the new line takes over, the existing track as its track 1 and a new track 2
on the empty side of the island, which leaves track 1 by a turnout south of the platform
(`pinch`: the throat is too cramped to double, within 90 m the single track splits three
ways). Past the station the line takes the North Shore Branch's curve west and leaves its
right of way at once, by New Brighton, rising onto the approach viaduct; none of the branch
further west is reactivated, and the ballpark is the only stop on the island.

The crossing. Near the Kill Van Kull's east end, from New Brighton to Constable Hook: about
500 m from shore to shore along the line, which crosses on the skew, most of it the dredged
channel to Port Newark and Elizabeth. Ships need the Bayonne Bridge's 66 m air draft; a high
bridge with 3% grades would need over 2 km of approach each side, which there is not room for,
so this is a vertical-lift bridge, as the Staten Island Railway's own Arthur Kill bridge is, on
approach viaducts at a modest height.

Bayonne. The line stays on the viaduct over Constable Hook's tank farm rather than coming
down among the tanks and yard tracks, and comes down onto the northernmost of the industrial
tracks, the Constable Hook Industrial Track, west of the tanks. From there it runs along that
track's right of way west, on its south side: the freight track is left as it is, beside the
line, rather than shared (River Line style, freight at night) — it serves the tank farm's
sidings, which a shared double track would have to be switched into. Where the industrial
track crosses Route 440 it does so today on its own bridge (the way is mapped `bridge=yes`,
over the highway at grade; it is the only place a rail line crosses 440 here); the line
crosses beside it on a new bridge, curves round on the far, west side of 440 where the freight
track turns north, and joins the light rail's double track at the south end of 22nd Street:
track 1 takes over the east track from the switch where the double track begins (110 m), and
the light rail's single track from 8th Street keeps that switch onto the west one. So 8th Street stays, served
by the light rail's branch (a shuttle, or a branch of the 7) rather than by through trains: a
line coming along the industrial tracks from the east meets 8th Street's stub from the wrong
end, and could only go on to Jersey City by reversing there.

Choices made without asking: drawn as a subway (`.subway`), because the Staten Island Railway
runs R211 / R44 subway cars and OpenStreetMap maps it `railway=subway`; the ballpark station's
island kept, 120 m; no stop in Bayonne before 22nd Street (Constable Hook is all industry);
the freight track kept beside the line, not shared; the light rail's double track taken as it
is mapped (3 m between tracks, so track 2 lands 1.9 m off it). -/
namespace BallparkBayonne
open Crayon

def line : Alignment := {
  heading := some 330   -- north-north-west out of the throat towards the ballpark station
  tracks := 2
  ties := {
    start := [(1, { way := 450261823, node := some ⟨-74.0766518, 40.644618⟩ })]   -- the reference: the North Shore Branch track at the ballpark station's south end (track 2 joins by `pinch`)
    «end» := [
      (1, { way := 46907167, node := some ⟨-74.1167793, 40.6608838⟩ }),   -- onto the light rail's east track at the south end of 22nd Street
      (2, { way := 389137961, reportOnly := true })]                      -- its west track beside it (3 m away as mapped)
  }
  elements := [
    .tangent 126.506,           -- the ballpark station
    .curve 180 40 77.085,       -- left, on the North Shore Branch's curve west
    .tangent 705.377,           -- off the right of way by New Brighton, onto the viaduct
    .curve (-400) 40 144.911,   -- right, out over the Kill Van Kull
    .tangent 550.966,           -- the lift bridge, and over the tank farm
    .curve 500 40 363.996,      -- left, round to the west over the tanks
    .tangent 117.165,           -- down onto the Constable Hook Industrial Track's right of way
    .curve (-1500) 60 192.020,  -- along it, on its south side
    .tangent 41.970,
    .curve 350 40 163.377,
    .tangent 1.509,
    .curve (-500) 40 195.739,
    .tangent 93.924,
    .curve (-800) 60 244.141,   -- right, towards Route 440
    .tangent 130,
    .curve (-300) 40 90.9,      -- right, onto the freight bridge's line (25°), over Route 440 beside it
    .curve (-150) 40 77.8,      -- right, round on the west side of 440 (45°)
    .tangent .fit,              -- (fit: length so the curve lands on the light rail's line)
    .curve (-150) 40 .fit,      -- right, onto the light rail's line (fit: arc from the bearings)
    .tangent .fit]              -- onto the light rail's double track (fit)
  levels := [
    (⟨-74.0845, 40.6478⟩, .bridge),    -- the approach viaduct, the lift bridge, and the viaduct over the tank farm
    (⟨-74.1035, 40.6562⟩, .surface),   -- down beside the Constable Hook Industrial Track, west of the tanks
    (⟨-74.1150, 40.6569⟩, .bridge),    -- up over Route 440
    (⟨-74.1185, 40.6590⟩, .surface)]   -- down on the far side, to the light rail's level
}

/-- track 2 into track 1 south of the ballpark station: a turnout, drawn from track 2's start
towards St. George -/
def pinch : Alignment := {
  switchAtEnd := true
  start := some ⟨-74.0767322, 40.6445832⟩   -- `line`'s track 2 at its start
  bearing := 150.352            -- `line`'s start bearing, turned round
  tracks := 1
  ties := {
    «end» := [(1, { way := 796577952, node := some ⟨-74.0761255, 40.643946⟩ })]   -- onto the single track, at the throat's switch
  }
  elements := [
    .curve 100 0 24.435,        -- left, towards track 1 (14°)
    .tangent .fit,              -- (fit: length so the turnout lands on it)
    .curve (-150) 0 .fit,       -- the turnout onto track 1: a tight lead curve, as in the throat
    .tangent .fit]              -- along the single track to the tie (fit)
}

def island : List Platform := [{ ref := "A", between := some (1, 2), width := 4.6 }]

def ballpark : Station := {
  name := "Richmond County Bank Ballpark"
  on := "line"
  near := ⟨-74.077004, 40.645088⟩   -- the existing island, between Wall Street and Hamilton Avenue
  length := 120
  platforms := island
  edgeGap := 1.6
  taper := 60   -- track 2 comes in at the island's spacing and narrows to the line's past it
  tangentMargin := 5
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  [450261823, 450261824,   -- the single track through the ballpark station
   747361471, 95466092, 46907168]   -- the light rail's east track from its switch to 22nd Street, which track 1 takes over

def crayon : Crayon := {
  dir := "crayons/ballpark-bayonne"
  output := "ballpark_bayonne.geojson"
  alignments := [("line", line), ("pinch", pinch)]
  main := "line"
  kind := .subway
  stations := [ballpark]
  trackSpacing := 3.9
  origin := ⟨-74.0766518, 40.644618⟩   -- the start tie node
  view := "14/40.652/-74.097"
  level := .surface
  replaced
}

end BallparkBayonne
