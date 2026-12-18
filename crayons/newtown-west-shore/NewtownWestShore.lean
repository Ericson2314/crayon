import Crayon.Spec
/-! The proposal: Alon Levy's Newtown–West Shore tunnel ("Assume Normal Costs: An Update",
2023; 9.7 km, $4 billion), the main new regional rail tunnel of their plan. The West Shore
side (the River Line and Northern Branch at North Bergen, which in the plan carry the
Pascack Valley and Bergen County lines) dives under the Palisades, crosses the Hudson to a
station at 10th Avenue and 44th Street, then Times Square between 7th and 8th Avenues and
Grand Central, carries on east-south-east under the East River to Hunters Point in Long
Island City, and comes up onto the LIRR Montauk Branch at Blissville, whose freight tracks
take it on through Maspeth, Fresh Pond, Middle Village and Glendale.

Laid out as one straight from Weehawken to Long Island City along the cross streets'
bearing, as the map draws it: in from the Northern Branch tracks just south of their
junction with the River Line, a 600 m curve left under the Palisades, the straight through
the five stations, then a reverse curve in Long Island City down onto the Montauk Branch's
straight past Greenpoint Avenue.

Choices made without asking: the tie is on the Northern Branch rather than the River Line
(the two meet just north of it, so both reach the tunnel); the Weehawken stop is deep under
the top of the Palisades near Boulevard East, where the map puts it; Grand Central is a
cross platform under 43rd–44th Streets at Lexington Avenue, below the existing levels; the
Montauk Branch's own new stops (Blissville, Maspeth, Fresh Pond, Middle Village, Glendale)
are on existing track, which the tool does not place stations on, so they are not drawn. -/
namespace NewtownWestShore
open Crayon

def link : Alignment := {
  heading := some 206   -- south-south-west down the Northern Branch
  tracks := 2
  ties := {
    start := [
      (1, { way := 95454823, node := some ⟨-74.0358613, 40.7854998⟩ }),   -- the reference: Northern Branch track 2, south of the River Line junction
      (2, { way := 95475292, reportOnly := true })]                        -- Northern Branch track 1 beside it
    «end» := [
      (1, { way := 95290229, node := some ⟨-73.9299056, 40.7286739⟩ }),   -- onto Montauk Branch (NYAR Secondary) track 2 at Greenpoint Avenue
      (2, { way := 203431392, reportOnly := true })]                       -- track 1 beside it
  }
  elements := [
    .tangent 115.906,           -- off the Northern Branch
    .curve 600 60 849.254,      -- left under the Palisades
    .tangent 8134.754,          -- under Weehawken, the Hudson, 44th Street and the East River; five stations
    .curve (-800) 60 361.285,   -- right under Long Island City
    .tangent .fit,              -- south-south-east (fit: length so the curve lands on the Montauk Branch)
    .curve 800 60 .fit,         -- left onto the Montauk Branch (fit: arc from the bearings)
    .tangent .fit]              -- onto track 2 (fit: length to the tie)
  levels := [
    (⟨-74.0385, 40.7818⟩, .tunnel),    -- portal in the curve off the Northern Branch
    (⟨-73.9345, 40.7298⟩, .surface)]   -- up beside Newtown Creek
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 6.0 },
  { ref := "B", outside := some 2, width := 6.0 }]

def stop (name : String) (near : LonLat) : Station :=
  { name, on := "link", near, length := 300, platforms := sides, edgeGap := 1.6 }

def crayon : Crayon := {
  dir := "crayons/newtown-west-shore"
  output := "newtown_west_shore.geojson"
  alignments := [("link", link)]
  main := "link"
  stations := [
    stop "Weehawken" ⟨-74.0258, 40.7738⟩,            -- under Boulevard East
    stop "10 Av–44 St" ⟨-73.9952, 40.7605⟩,          -- with the Empire Connection's stop
    stop "Times Sq" ⟨-73.9868, 40.7568⟩,             -- between 7th and 8th Avenues
    stop "Grand Central" ⟨-73.9776, 40.7531⟩,        -- under 43rd–44th Streets at Lexington Avenue
    stop "Hunters Point" ⟨-73.9545, 40.7437⟩]        -- under Vernon Boulevard, by the 7's Vernon–Jackson
  trackSpacing := 4.0
  origin := ⟨-74.0358613, 40.7854998⟩   -- the start tie node
  view := "12.6/40.757/-73.985"
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  level := .surface
  replaced := fun _ _ _ => []
}

end NewtownWestShore
