import Crayon.Spec
/-! The proposal: QueensLink (thequeenslink.org), the M train extended from the Queens
Boulevard Line down the abandoned LIRR Rockaway Beach Branch to the IND Rockaway Line, the
first north–south subway through central Queens. From the Queens Boulevard local tracks east
of 63rd Drive–Rego Park, a new two-tube tunnel under 67th Avenue reaches the branch at Fleet
Street and runs under it to Metropolitan Avenue; the tracks come out south
of the station, cross the LIRR Lower Montauk Branch (the NYAR freight tracks) and Union
Turnpike on a new bridge, run through Forest Park in the old cut, on the embankment through
Woodhaven and on a new viaduct in place of the old one through Ozone Park, and join the
Rockaway Line where the A trains come down from the Fulton Street Line at Liberty Avenue. Four
stations: Metropolitan Avenue–Parkside, Jamaica Avenue–104th Street (the J and Z), Atlantic
Avenue–Woodhaven (the LIRR Atlantic Branch below), Liberty Avenue–Rockaway Boulevard (the A).

The route is laid out by tangent points on the branch's own straights (the start straight is
the Rockaway Line's, which is the branch's to within 3 m as far as Jamaica Avenue), with the
67th Avenue straight; the two tracks' last straights onto the locals solved by the fit.
Drawn from the south: it starts on the Rockaway Line's tracks 4 and 3 where they are still
straight, south of the A's ramp up to the Fulton Street Line.

The junction with Queens Boulevard uses the line's provision for it (1933): bellmouths off
both locals between 63rd Drive and 67th Avenue (Andrew Lynch's NYC track map, note 35). From
front-window rides (WTAE's R to Forest Hills and to Bay Ridge), the south one leaves the
Jamaica-bound local about 450 m east of 63rd Drive's platforms, by 66th Avenue, and the north
one the Manhattan-bound local just east of the platforms; on Lynch's map each is a switch, a
tighter curve, then a tube beside the line, descending, the north one crossing under it to
meet the south one. So the spur turns off the branch under 67th Avenue (QueensLink's own
alignment, which keeps the Forest Hills Little League fields), and the tracks part beneath
Queens Boulevard: the southbound one (`south`) curves into a tube beside the south local and
joins it at the south bellmouth; the northbound one (`north`) crosses under all four tracks,
runs west in a tube beside the north local and joins it at the north bellmouth. Each joins as
a switch does: a tight curve in at a #8 turnout's angle (7.2°), then the turnout's lead curve
(about 230 m, no spiral), the switch drawn where it meets the local.

Choices made without asking: side platforms, 600 ft (183 m), as the old branch had.

The M takes all the Rockaway service, to Far Rockaway and Rockaway Park (the plan leaves the
split open; the Rockaway Park shuttle goes either way), so the A's connection down from the
Fulton Street Line at Liberty Avenue goes and the A runs to Lefferts Boulevard only. -/
namespace QueensLink
open Crayon

def line : Alignment := {
  heading := some 340   -- north up the branch from the Rockaway Line
  tracks := 2
  ties := {
    start := [
      (1, { way := 46892612, node := some ⟨-73.8385261, 40.6775368⟩ }),   -- the reference: Rockaway Line track 4, the last node before the A's ramp bends away
      (2, { way := 60093055 })]                                            -- track 3 beside it
  }
  elements := [
    .tangent 2056.848,          -- up the branch: Liberty Avenue, Atlantic Avenue, Jamaica Avenue
    .curve 1800 60 303.395,     -- left, onto the branch's line through Forest Park
    .tangent 998.280,           -- through Forest Park
    .curve (-900) 60 353.785,   -- right, onto the bridge over the Lower Montauk and Union Turnpike
    .tangent 1011.052,          -- Metropolitan Avenue; into the tunnel
    .curve (-300) 40 122.476,   -- right at Fleet Street, off the branch and under 67th Avenue
    .tangent 583.5]             -- under 67th Avenue, to where the tracks part (`south`, `north`)
  levels := [
    (⟨-73.83946, 40.67928⟩, .bridge),    -- onto the viaduct past the A's ramp, over Liberty Avenue
    (⟨-73.84490, 40.69050⟩, .surface),   -- the embankment north of Atlantic Avenue
    (⟨-73.84632, 40.69350⟩, .bridge),    -- over Jamaica Avenue
    (⟨-73.84755, 40.69600⟩, .surface),   -- the embankment and Forest Park's cut
    (⟨-73.85566, 40.70620⟩, .bridge),    -- the new bridge over Union Turnpike and the Lower Montauk
    (⟨-73.85684, 40.70810⟩, .surface),   -- the covered section
    (⟨-73.85710, 40.71000⟩, .tunnel)]    -- the portal, south of Metropolitan Avenue
}

/-- the southbound track from the south (Jamaica-bound) local: at the south bellmouth, a curve
off the local onto 66th Avenue. Drawn from where the tracks part under 66th Avenue (track 2's
place in `line`'s band) onto the local. -/
def south : Alignment := {
  switchAtEnd := true
  start := some ⟨-73.85480433, 40.72545406⟩   -- `line`'s track 2 at its end
  bearing := 25.6954             -- `line`'s end bearing
  tracks := 1
  ties := {
    «end» := [(1, { way := 818901045, node := some ⟨-73.8605909, 40.7294256⟩ })]   -- onto local track 2 (the tie is east of 63rd Drive's platforms; the switch is at the bellmouth)
  }
  elements := [
    .curve 160 40 211.271,      -- left, round into a tube beside the south local, 6 m south of it
    .tangent 20,                -- beside the local, rising
    .curve (-150) 0 18.85,      -- right, the tight curve in towards the local (7.2°)
    .tangent .fit,              -- in towards the local (fit: length so the turnout lands on it)
    .curve 230 0 .fit,          -- the turnout onto the local: a #8's lead curve (about 230 m, no spiral), at the south bellmouth by 66th Avenue
    .tangent .fit]              -- along the local to the tie (fit)
  levels := [(⟨-73.85478377, 40.72548644⟩, .tunnel)]
}

/-- the northbound track to the north (Manhattan-bound) local, with no crossing at grade: on
straight under 66th Avenue beneath all four Queens Boulevard tracks, then round to the west on
the north side, and onto the local from its own side (the north bellmouth, which bends north
off the local, drops, and crosses under). -/
def north : Alignment := {
  switchAtEnd := true
  start := some ⟨-73.85476075, 40.72543817⟩   -- `line`'s track 1 at its end
  bearing := 25.6954
  tracks := 1
  ties := {
    «end» := [(1, { way := 818901105, node := some ⟨-73.8605296, 40.7295172⟩ })]   -- onto local track 1, east of 63rd Drive's platforms
  }
  elements := [
    .tangent 33.4,              -- on under 67th Avenue, under the Queens Boulevard tracks
    .curve 150 40 195.567,      -- left, round into a tube beside the north local, 6 m north of it
    .tangent 365,               -- west beside the local, rising: the north bellmouth's long tube
    .curve 150 0 18.85,         -- left, the tight curve in towards the local (7.2°)
    .tangent .fit,              -- in towards the local (fit: length so the turnout lands on it)
    .curve (-230) 0 .fit,       -- the turnout onto the local from the north: a #8's lead curve, just east of 63rd Drive's platforms
    .tangent .fit]              -- along the local to the tie (fit)
  levels := [(⟨-73.85474019, 40.72547055⟩, .tunnel)]
}

/-- two side platforms -/
def sides : List Platform := [
  { ref := "A", outside := some 1, width := 4.5 },
  { ref := "B", outside := some 2, width := 4.5 }]

def libertyAvenue : Station := {
  name := "Liberty Avenue–Rockaway Boulevard"
  on := "line"
  near := ⟨-73.8407, 40.6822⟩   -- on the viaduct north of Liberty Avenue
  length := 183
  platforms := sides
  edgeGap := 1.6
  -- the A's Rockaway Boulevard, by a passage along Liberty Avenue: the ends of its two
  -- platforms (ways 426287764 and 426287765), which its station area is built around
  groupedWith := [⟨-73.8426744, 40.6805804⟩, ⟨-73.8449416, 40.6801746⟩,
                  ⟨-73.8427157, 40.6807360⟩, ⟨-73.8450844, 40.6803299⟩]
}

def atlanticAvenue : Station := {
  name := "Atlantic Avenue–Woodhaven"
  on := "line"
  near := ⟨-73.8443, 40.6894⟩   -- over Atlantic Avenue, and the LIRR's closed Woodhaven station below
  length := 183
  platforms := sides
  edgeGap := 1.6
}

def jamaicaAvenue : Station := {
  name := "Jamaica Avenue–104th Street"
  on := "line"
  near := ⟨-73.8464, 40.6940⟩   -- south of Jamaica Avenue, so the platforms end before the curve
  length := 183
  platforms := sides
  edgeGap := 1.6
  -- the J's 104th Street: the ends of its two platforms (ways 804714894 and 804714895)
  groupedWith := [⟨-73.8432987, 40.6951266⟩, ⟨-73.8452882, 40.6951030⟩,
                  ⟨-73.8433013, 40.6952721⟩, ⟨-73.8453282, 40.6952514⟩]
}

def metropolitanAvenue : Station := {
  name := "Metropolitan Avenue–Parkside"
  on := "line"
  near := ⟨-73.8573, 40.7115⟩   -- under Metropolitan Avenue
  length := 183
  platforms := sides
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the branch from the Rockaway Line to Fleet Street, rebuilt: the four-track viaduct through
  -- Ozone Park and the two tracks north of Atlantic Avenue. North of Fleet Street the line is in
  -- tunnel under 67th Avenue, and the branch there (Rego Park Gardens in the plan) stays.
  [291268497, 291504347,                                                -- south of Liberty Avenue
   291408296, 564150298, 291408295, 291408318,                          -- the viaduct, over Liberty Avenue
   291408305, 291408329, 675190153, 675190155, 675190157, 675190154, 675190152, 675190151,
   675190156, 291408330, 291408308, 675190150,
   291408323, 291408326, 291408298, 291408309, 291408320, 291408306, 291408307, 291408299,
   291408332, 291408327, 291408301, 291408331, 291408293, 291408322, 291408317, 291408304,
   291408316, 1381847205, 1381847204, 291408325, 291408321, 1145467803,  -- to 97th Avenue
   1381847203, 1145467802, 291408312, 291408311, 291504345, 291504349,   -- over Atlantic Avenue
   291657880, 1239737150, 295768252, 291509566, 291509565,               -- over Jamaica Avenue
   1315642951, 1315642950, 1315642952, 1315642953, 1315642949,          -- Forest Park
   1315641492, 1315641491,                                              -- Union Turnpike
   291710333, 291710326, 291710332, 291710328, 291710325,               -- Metropolitan Avenue
   291710327, 291710331, 291710336, 291710329, 291710337, 291710330,    -- to Fleet Street
   -- the A's connection between the Fulton Street Line and the Rockaway Line: the M takes all
   -- the Rockaway service and the A runs to Lefferts Boulevard only
   95536909, 46340644,                                                  -- the ramp, Rockaway Line 3 and 4
   813014285, 813014286, 360576294, 426287754, 426287755, 360576296]    -- its switches on the el

def crayon : Crayon := {
  dir := "crayons/queenslink"
  output := "queenslink.geojson"
  alignments := [("line", line), ("south", south), ("north", north)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations := [libertyAvenue, atlanticAvenue, jamaicaAvenue, metropolitanAvenue]
  trackSpacing := 4.08   -- Rockaway Line tracks 3 and 4 at the tie, as mapped
  origin := ⟨-73.8385261, 40.6775368⟩   -- the start tie node
  view := "13.4/40.703/-73.851"
  level := .surface
  replaced
}

end QueensLink
