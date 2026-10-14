import Crayon.Spec
/-! The proposal: a regional through-line from Atlantic Terminal in Brooklyn to New Jersey,
the Brooklyn–Hudson County link of the through-running plan. From the terminal it runs
north-west under downtown Brooklyn (Borough Hall), under the East River to lower Manhattan
(Fulton St–WTC), under the Hudson to Jersey City's waterfront (Newport), and on under Jersey
City to the foot of Bergen Hill, where it comes into the open in the reopened Bergen Arches
(the Erie cut). Where the Morris & Essex lines cross the cut on their way into the Bergen
tunnels to Hoboken is a transfer station (Tonnelle Circle): platforms in the cut, and
platforms on the four Morris & Essex tracks above, on the short plain stretch over the
crossing between the West End switches and the tunnel portal. At the west end of the cut the link joins the NJ Transit Main Line
at West End, so trains carry on to Secaucus and the Main and Bergen County lines, rather
than merging with the Hoboken trains as the Main Line does today.

The route is laid out by tangent points through the stops, with the last straight and curve
solved by the fit onto the Main Line. In tunnel from the terminal to the east end of the cut,
then in the open. Choices made without asking: the stops sit under Court Street at Borough
Hall, under Fulton Street at Fulton Center, and under the PATH station at Newport; the Main
Line is joined on its eastern pair, tracks 3 and 1. -/
namespace AtlanticBergen
open Crayon

def link : Alignment := {
  heading := some 318   -- west-north-west out of the terminal, on the platform tracks' line
  tracks := 2
  ties := {
    start := [
      (1, { way := 295106237, node := some ⟨-73.977273, 40.684727⟩ }),   -- the reference: Atlantic Terminal track 2's west end
      (2, { way := 295106238, reportOnly := true })]                      -- track 3 beside it (3.8 m here; the pair widens to the Main Line's 4.82 m)
    «end» := [
      (1, { way := 220548474, node := some ⟨-74.0681759, 40.7459045⟩ }),   -- onto Main Line track 3 at West End
      (2, { way := 220548475 })]                                            -- Main Line track 1 beside it
  }
  elements := [
    .tangent 310.546,           -- out of the terminal
    .curve 600 60 78.853,       -- left, towards Borough Hall
    .tangent 1401.707,          -- under downtown Brooklyn; Borough Hall
    .curve (-600) 60 149.440,   -- right, onto the East River crossing's line
    .tangent 3545.614,          -- under the East River and lower Manhattan; Fulton St–WTC
    .curve 600 60 390.295,      -- left, under the Hudson, onto the waterfront's line
    .tangent 1845.012,          -- under the Hudson and Jersey City's waterfront; Newport
    .curve (-600) 60 320.133,   -- right, onto the cut's line at the foot of Bergen Hill
    .tangent .fit,              -- through the Bergen Arches; Tonnelle Circle (fit: length so the curve lands on the Main Line)
    .curve (-500) 60 .fit,      -- right onto the Main Line (fit: arc from the bearings)
    .tangent .fit]              -- onto the Main Line (fit: length to the tie)
  levels := [(⟨-74.052656, 40.731203⟩, .surface)]   -- out of tunnel at the east end of the cut
}

/-- two side platforms on the link's pair -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 5.0 },
  { ref := "B", outside := some 2, width := 5.0 }]

def boroughHall : Station := {
  name := "Borough Hall"
  on := "link"
  near := ⟨-73.9906, 40.6928⟩   -- under Court Street at Joralemon Street
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def fultonStWtc : Station := {
  name := "Fulton St–WTC"
  on := "link"
  near := ⟨-74.0105, 40.7111⟩   -- between Fulton Center and the World Trade Center
  length := 250
  platforms := sides
  edgeGap := 1.6
}

def newport : Station := {
  name := "Newport"
  on := "link"
  near := ⟨-74.0348, 40.7268⟩   -- under the PATH station
  length := 250
  platforms := sides
  edgeGap := 1.6
}

/-- the transfer: platforms in the cut, and on the Morris & Essex tracks above, on the 180 m
of plain track over the crossing between the West End interlocking's switches and the Bergen
tunnel portal (the tracks are 4.2 m apart, so side platforms outside the outer two, 3 to the
north and 4 to the south) -/
def tonnelleCircle : Station := {
  name := "Tonnelle Circle"
  on := "link"
  near := ⟨-74.0636, 40.7405⟩   -- under the Morris & Essex bridge over the cut
  length := 250
  platforms := sides
  edgeGap := 1.6
  transfer := [
    { ref := "C", ways := [214528373, 220548300, 220548308, 801748469], side := .right,   -- north of track 3 (the ways run west)
      centre := ⟨-74.0634, 40.7406⟩, length := 180, width := 5.0 },
    { ref := "D", ways := [220548296, 340951399, 214500836], side := .right,              -- south of track 4 (the ways run east)
      centre := ⟨-74.0634, 40.7405⟩, length := 180, width := 5.0 }]
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the Erie side's way into Hoboken goes: the Main Line from West End south-east into the
  -- Morris & Essex junction and the Bergen tunnels. Tracks 3 and 1 become the link (their tie
  -- ways are removed whole and redrawn north of the tie); 4 crosses over onto 2 and 2 onto 1
  -- north of West End (`extras`), and 2 and 4 go from there. The West End wye towards Kearny stays.
  [220548474, 220548475,                                            -- Main Line 3 and 1 (the tie ways)
   220548476, 220548480,                                            -- Main Line 2 and 4 from the crossovers to West End
   220548287, 220548294, 220548326, 220548345,                      -- the four tracks over the West End bridge
   220548282, 220548302, 220548324, 220548340,                      -- on south-east to the junction
   801748458, 801748459, 801748460, 801748461, 801748464, 801748465, 801748466,   -- into the Morris & Essex tracks
   340951393, 340951410]                                            -- the last stubs before the tunnel

/-- the Main and Bergen County lines' four tracks funnel into the link's two, in stages so
nothing crosses a live track: north of West End track 4 crosses over onto 2, then 2 (with
4's traffic) onto 1; 3 is untouched. Track 2 is redrawn as far as its crossover. -/
def extras : List Extra := [
  .join "Main Line 4 onto 2" 220548480 ⟨-74.0693453, 40.7493736⟩ false (some 0) false
        220548476 ⟨-74.0688186, 40.7477165⟩,
  .along "Main Line 2 to its crossover" [220548476] (some (⟨-74.0692876, 40.7493484⟩, ⟨-74.0687114, 40.7473461⟩)),
  .join "Main Line 2 onto 1" 220548476 ⟨-74.0687114, 40.7473461⟩ false (some 0) false
        220548475 ⟨-74.0682319, 40.7458958⟩]

def crayon : Crayon := {
  dir := "crayons/atlantic-bergen"
  output := "atlantic_bergen.geojson"
  alignments := [("link", link)]
  main := "link"
  stations := [boroughHall, fultonStWtc, newport, tonnelleCircle]
  extras
  trackSpacing := 4.82   -- Main Line tracks 3 to 1 at the tie, as mapped
  origin := ⟨-73.977273, 40.684727⟩   -- the start tie node
  view := "12.3/40.715/-74.02"
  level := .tunnel
  replaced
}

end AtlanticBergen
