import Crayon.Spec
/-! Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023): the
Hudson-Bergen Light Rail to Newark, 7 km (5 km elevated), as revised: a subway, not light
rail, joined through Newark Penn Station to the Newark City Subway, which is converted to
subway with it. The West Side Avenue branch carries on west past its terminal in one
straight, elevated across the Hackensack to Kearny Point, across the Passaic and the New
Jersey Turnpike to Doremus Avenue, and into Newark's Ironbound in tunnel (St. Charles Street,
Wilson Avenue), then bends north onto the east ends of the City Subway's platform tracks at
Newark Penn Station, and trains run on through, Newark Penn to Grove Street, instead of
turning.

No point in a loop when the trains can carry on: the City Subway's turning loop at Newark
Penn, the balloon south of its platforms (ways 11614405, 801819331, 801819334–801819339,
801795652), goes (`replaced`); its platforms stay, as the through station. The City Subway,
Newark Penn to Grove Street with its yards and sidings, already grade-separated (largely in
tunnel in the old Morris Canal bed, then on its own right of way), is redrawn as subway on its
own geometry (`converted`), and so is the West Side Avenue branch from the junction south of
Liberty State Park. Their light-rail stations are left as they are: the tool cannot put a
station on existing track, so they are not hidden and redrawn as subway stations.

Not drawn, said here: the Broad Street extension (Newark Penn to Broad Street station, on the
surface with street crossings) shares the City Subway's tracks through Newark Penn. It is
left as light rail; with the City Subway a subway it needs either converting too (its street
crossings grade-separated) or cutting back to a terminal of its own north of Newark Penn. At
the other end the West Side Avenue branch meets the 7 (`seven-hoboken`) at the light rail's
junction south of Liberty State Park, and the two share the station there and the tracks to
the junction: the Newark line would turn back on the 7's platforms at Liberty State Park, or
the two would run through as one; separating them needs new platforms there.

The map's line is nearly straight, and so is this: the branch's own line from West Side
Avenue, which passes within about 100 m of the map's stations.

Choices made without asking: the stations' names and exact places (the map does not label
new stations; Doremus Avenue is added between Kearny Point and the Ironbound, which the plan's
text names); the branch is single track at West Side Avenue, and the new line is double
track from there (the second track is drawn beside it); the portal at the Ironbound's east
edge; the reverse curve into Newark Penn (300 m, then 150 m); platforms of 90 m, as long as
the City Subway's. -/
namespace HblrNewark
open Crayon

def line : Alignment := {
  heading := some 288   -- west, on along the branch
  tracks := 2
  ties := {
    start := [(1, { way := 11633980, node := some ⟨-74.0778009, 40.7122204⟩ })]   -- the West Side Avenue branch, east of the station
    «end» := [
      (1, { way := 801819330, node := some ⟨-74.1630206, 40.7351432⟩ }),   -- onto the east end of a City Subway platform track at Newark Penn
      (2, { way := 801819332, reportOnly := true })]                      -- and the next one
  }
  elements := [
    .tangent 6930,              -- West Side Avenue, Kearny Point, Doremus Avenue, the Ironbound, Wilson Avenue
    .curve (-300) 40 68,        -- right, north towards Newark Penn
    .tangent .fit,              -- (fit: length so the curve lands on the platform tracks)
    .curve 150 10 .fit,         -- left, onto their line (fit: arc from the bearings)
    .tangent .fit]              -- to the tie (fit)
  levels := [
    (⟨-74.0870, 40.7146⟩, .bridge),    -- up past West Side Avenue, over the Hackensack
    (⟨-74.1370, 40.7273⟩, .tunnel)]    -- down into the Ironbound
}

def sides : List Platform := [
  { ref := "A", outside := some 1, width := 3.5 },
  { ref := "B", outside := some 2, width := 3.5 }]

def station (name : String) (near : LonLat) : Station :=
  { name, on := "line", near, length := 90, platforms := sides, edgeGap := 1.6 }

def stations : List Station := [
  station "Kearny Point" ⟨-74.1117, 40.7209⟩,
  station "Doremus Avenue" ⟨-74.1290, 40.7254⟩,
  station "Ironbound–St. Charles Street" ⟨-74.1440, 40.7293⟩,
  station "Wilson Avenue" ⟨-74.1525, 40.7316⟩]

/-- the City Subway's turning loop at Newark Penn, south of the platforms -/
def loop : List Nat :=
  [11614405, 801819331, 801819334, 801819335, 801819336, 801819337, 801819338, 801819339, 801795652]

/-- the Newark City Subway, Newark Penn to Grove Street, with its yards and sidings (not the
Broad Street extension, nor the loop) -/
def citySubway : List Nat :=
  [195846198, 195846212, 195846412, 195846413, 195846414, 195846417, 195920969, 411783635, 411783637,
   411783638, 411783641, 411783643, 411783644, 411783646, 411783647, 411783651, 411783654, 411783661,
   411783665, 411783673, 411783676, 411783677, 411783679, 411783680, 411798737, 411798741, 411798743,
   411798746, 411798747, 411798748, 411798753, 411798755, 411798757, 411798766, 411798768, 411817717,
   411817718, 411817719, 411817720, 411817721, 411817722, 411817724, 411817726, 411817731, 411817732,
   411817736, 801792831, 801792832, 801792833, 801792834, 801792835, 801792836, 801792837, 801792838,
   801792839, 801792840, 801792841, 801792842, 801792843, 801792844, 801792845, 801792846, 801792847,
   801792848, 801792849, 801792850, 801792851, 801792852, 801792853, 801792854, 801792855, 801792856,
   801792857, 801792858, 801792859, 801792861, 801792862, 801792863, 801792864, 801792865, 801792866,
   801792867, 801792868, 801795653, 801819324, 801819325, 801819326, 801819327, 801819328, 801819329,
   801819330, 801819332, 801819333, 801819340, 801819345, 801819346, 801819347, 801819348, 801819349,
   801819350, 801819351, 801819352, 801819353, 822781348, 1083878074, 1083878075, 1083879932,
   1083879933, 1083890678, 1215358288]

/-- the light rail's West Side Avenue branch, from the junction south of Liberty State Park to
West Side Avenue -/
def westSideAvenue : List Nat :=
  [800487218, 800487219, 389200413, 84635112, 800487216, 800487217, 389200414, 389200415, 84635096,
   389200421, 11633980, 389200418, 800487220, 800487221, 800487222, 389200416, 389200420]

def crayon : Crayon := {
  dir := "crayons/hblr-newark"
  output := "hblr_newark.geojson"
  alignments := [("line", line)]
  main := "line"
  kind := .subway
  transferRadius := 200   -- grouped with the existing stations whose platforms come this near
  stations
  extras := [
    .converted "Newark City Subway, as subway" citySubway,
    .converted "West Side Avenue branch, as subway" westSideAvenue]
  trackSpacing := 3.9
  origin := ⟨-74.0778009, 40.7122204⟩   -- the start tie node
  view := "13.4/40.724/-74.12"
  level := .surface
  replaced := fun _ _ _ => loop ++ citySubway ++ westSideAvenue
}

end HblrNewark
