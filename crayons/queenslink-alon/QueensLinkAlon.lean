import Crayon.Spec
/-! Alon Levy, "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): their
QueensLink, the M train from the Queens Boulevard Line down the abandoned LIRR Rockaway Beach
Branch to the IND Rockaway Line, drawn differently from ours (`queenslink`). The M leaves the
Queens Boulevard locals east of Forest Hills–71st Avenue (where it ends today) and runs
south-west in a new tunnel, under the LIRR Main Line, to a station near Metropolitan Avenue
(about 450 m east of ours, by Park Lane South), then under Union Turnpike and the Jackie
Robinson Parkway into Forest Park, where it meets the branch; stations at Union Turnpike and
at Myrtle Avenue in the park, then as ours: Jamaica Avenue–104th Street (the J and Z),
Atlantic Avenue–Woodhaven, Liberty Avenue–Rockaway Boulevard (the A), and onto the Rockaway
Line. The M takes over the Rockaways.

South of Forest Park this is `queenslink`'s geometry: the same start ties on the Rockaway
Line, the same first tangent and curve, and south of the park the same levels, stations and
replaced track. It leaves our line on the branch's Forest Park straight, before the branch's
bend onto the bridge over Union Turnpike: a right curve (200 m) onto a straight at 44° to
Queens Boulevard, which passes 40 m from the plan's Metropolitan Avenue station and ends where
the tracks part, just north of the LIRR Main Line, south of Queens Boulevard. The numbers were
worked out by hand from the plan's points (georeferenced by an affine fit on eight existing
stations, about 100 m residuals) and OSM's tracks.

East of Forest Hills–71st Avenue's platforms, OSM maps the four tracks (2, 4, 3, 1 from the
south), then the switches off all four into the Jamaica Yard leads, which drop between the
express tracks and run east under the line: there is no bellmouth or provision here, nor tail
tracks to use. So the junction is new, between the platforms' east end and the yard leads'
switches, built as `queenslink`'s: the southbound track (`south`) curves left round into a tube
6 m south of the south (Jamaica-bound) local, and joins it by a turnout; the northbound track
(`north`) carries straight on under all four tracks (and the yard leads as they drop), round
to the west in a tube 6 m north of the north (Manhattan-bound) local, and joins it from its
own side. Each joins as a switch does: a tight curve in at a #8 turnout's angle (7.2°), then
the turnout's lead curve (about 230 m, no spiral), the switch drawn where it meets the local.

Choices made without asking: side platforms of 183 m (600 ft), as in ours. The plan's
Union Turnpike station dot is on the bend off the branch and its Myrtle Avenue one only about
400 m south of it; the stations have to be on straight track, so Union Turnpike is about 250 m
south of the dot (just south of the Jackie Robinson Parkway, the bend clear of its platforms)
and Myrtle Avenue about 120 m south of its dot. Through Forest Park the line is in the old cut
as far as the Myrtle Avenue station, then goes down into tunnel before Union Turnpike (the
branch rose there to bridge the road and the Lower Montauk; this line goes under them). The
two tracks keep the Rockaway Line's spacing (4.08 m) to where they part. -/
namespace QueensLinkAlon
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
    .tangent 2056.848,          -- up the branch: Liberty Avenue, Atlantic Avenue, Jamaica Avenue (as `queenslink`)
    .curve 1800 60 303.395,     -- left, onto the branch's line through Forest Park (as `queenslink`)
    .tangent 933.145,           -- through Forest Park: Myrtle Avenue, Union Turnpike
    .curve (-200) 40 224.376,   -- right, off the branch, under Union Turnpike and the Lower Montauk
    .tangent 1562.854]          -- north-east: Metropolitan Avenue, under the LIRR Main Line, to where the tracks part (`south`, `north`)
  levels := [
    (⟨-73.83946, 40.67928⟩, .bridge),    -- onto the viaduct past the A's ramp, over Liberty Avenue
    (⟨-73.84490, 40.69050⟩, .surface),   -- the embankment north of Atlantic Avenue
    (⟨-73.84632, 40.69350⟩, .bridge),    -- over Jamaica Avenue
    (⟨-73.84755, 40.69600⟩, .surface),   -- the embankment and Forest Park's cut
    (⟨-73.85308, 40.70317⟩, .tunnel)]    -- the portal, between Myrtle Avenue and Union Turnpike
}

/-- the southbound track from the south (Jamaica-bound) local: drawn from where the tracks part
(`line`'s track 2 at its end) round to the west beside the local, and onto it -/
def south : Alignment := {
  switchAtEnd := true
  start := some ⟨-73.8417048, 40.7180089⟩   -- `line`'s track 2 at its end
  bearing := 44
  tracks := 1
  ties := {
    «end» := [(1, { way := 818901008, node := some ⟨-73.8435285, 40.7211525⟩ })]   -- local track 2 at the platforms' east end
  }
  elements := [
    .curve 160 40 249.6,        -- left, round into a tube beside the south local, 6 m south of it
    .tangent 20,                -- beside the local, rising
    .curve (-150) 0 18.85,      -- right, the tight curve in towards the local (7.2°)
    .tangent .fit,              -- in towards the local (fit: length so the turnout lands on it)
    .curve 230 0 .fit,          -- the turnout onto the local: a #8's lead curve (about 230 m, no spiral)
    .tangent .fit]              -- along the local to the tie (fit)
  levels := [(⟨-73.8417048, 40.7180089⟩, .tunnel)]
}

/-- the northbound track to the north (Manhattan-bound) local, with no crossing at grade: on
straight beneath all four Queens Boulevard tracks, then round to the west on the north side,
and onto the local from its own side -/
def north : Alignment := {
  switchAtEnd := true
  start := some ⟨-73.8416701, 40.7179835⟩   -- `line`'s track 1 at its end
  bearing := 44
  tracks := 1
  ties := {
    «end» := [(1, { way := 818901007, node := some ⟨-73.8434079, 40.7212973⟩ })]   -- local track 1 at the platforms' east end
  }
  elements := [
    .tangent 45.6,              -- on north-east, under the Queens Boulevard tracks
    .curve 150 40 231.5,        -- left, round into a tube beside the north local, 6 m north of it
    .tangent 30,                -- west beside the local, rising
    .curve 150 0 18.85,         -- left, the tight curve in towards the local (7.2°)
    .tangent .fit,              -- in towards the local (fit: length so the turnout lands on it)
    .curve (-230) 0 .fit,       -- the turnout onto the local from the north: a #8's lead curve
    .tangent .fit]              -- along the local to the tie (fit)
  levels := [(⟨-73.8416701, 40.7179835⟩, .tunnel)]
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

def myrtleAvenue : Station := {
  name := "Myrtle Avenue"
  on := "line"
  near := ⟨-73.85183, 40.70164⟩   -- in Forest Park's cut, about 120 m south of the plan's dot
  length := 183
  platforms := sides
  edgeGap := 1.6
}

def unionTurnpike : Station := {
  name := "Union Turnpike"
  on := "line"
  near := ⟨-73.85414, 40.70447⟩   -- under the park, the platforms ending before the bend off the branch
  length := 183
  platforms := sides
  edgeGap := 1.6
}

def metropolitanAvenue : Station := {
  name := "Metropolitan Avenue"
  on := "line"
  near := ⟨-73.85165, 40.71032⟩   -- by the plan's dot (about 40 m), by Metropolitan Avenue and Park Lane South
  length := 183
  platforms := sides
  edgeGap := 1.6
}

def replaced (_ : OsmData) (_ : Frame) (_ : Alignments) : List Nat :=
  -- the branch from the Rockaway Line through Forest Park, rebuilt (as `queenslink`); north of
  -- the park the branch is left as it is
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
   -- the A's connection between the Fulton Street Line and the Rockaway Line: the M takes all
   -- the Rockaway service and the A runs to Lefferts Boulevard only
   95536909, 46340644,                                                  -- the ramp, Rockaway Line 3 and 4
   813014285, 813014286, 360576294, 426287754, 426287755, 360576296]    -- its switches on the el

def crayon : Crayon := {
  dir := "crayons/queenslink-alon"
  output := "queenslink_alon.geojson"
  alignments := [("line", line), ("south", south), ("north", north)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations := [libertyAvenue, atlanticAvenue, jamaicaAvenue, myrtleAvenue, unionTurnpike,
               metropolitanAvenue]
  trackSpacing := 4.08   -- Rockaway Line tracks 3 and 4 at the tie, as mapped
  origin := ⟨-73.8385261, 40.6775368⟩   -- the start tie node
  view := "13.6/40.704/-73.848"
  level := .surface
  replaced
}

end QueensLinkAlon
