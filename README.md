# Railway crayons

Proposals for new railway alignments, drawn as overlays on OpenRailwayMap: each is a
horizontal alignment (tangents and spiral–arc–spiral curves) tied exactly to existing
tracks in OpenStreetMap, fitted, and rendered as GeoJSON in the map's overlay format.

The repository is a tool and the crayons it works on, kept apart.

## The tool (`Crayon/`, `Main.lean`)

Lean 4, a Lake project; `nix develop` gives the toolchain. `crayon <name> fit|export|test`
runs one step on one crayon, from the repository root:

- `fit` (`Crayon/Fit.lean`) solves the numbers the design leaves to it (marked `fit`) into
  the crayon's `fit.json`, so the ties hold and the station sits over its corridor: start
  point and bearing, curve arcs and radii, tangent lengths, the divergence chainage.
- `export` (`Crayon/Export.lean`) renders the crayon's GeoJSON (WGS84) in OpenRailwayMap's
  overlay format: an object keyed by tile layer, each value with up to two plain GeoJSON
  FeatureCollections, `added` and `removed` (either left out when empty). `added` holds the
  features that layer's style draws (one way per track in `railway_line_high`, the station
  and platforms in the station layers); `removed` the layer's existing features the
  proposal takes away, each by its tile id as the Feature's `id`. Under `railway_line_high`
  these are the existing tracks the proposal replaces (by OSM way id); a crayon lists any
  other features it replaces, such as a station, by tile layer (`removesAlso`). The map
  uses only a removed feature's `id`; its properties and geometry are a snapshot of the
  existing feature as the proposal was drawn against it (the OSM tags and geometry from
  `osm_rail.json` where the id names a way or a stop position node there, else `null`), so
  that a change to it since shows the proposal needs rebasing. Prints the minimum curve
  radius of each line.
- `test` (`Crayon/Test.lean`) is the smoke test: at every tie, end point on the OSM node
  (1 cm) and final slope equal to the way's (0.01°).

`nix build .#overlays` builds every crayon's overlay and every group's, `<name>.geojson` each;
they are kept on the `overlays` branch (copy them into its worktree and commit), so a map can
load one by URL from raw.githubusercontent.com, and its README links to each.

And for drawing a new crayon: `crayon plan <spec.json>` (`Crayon/Plan.lean`) lays out an
alignment's tangents and curves along a guide line (such as a proposal's drawn line) from a
start tie, the same start the fit takes, and prints them for the design module; `crayon
fetch-osm` (`Crayon/Fetch.lean`) fetches a crayon's OSM extract from Overpass; `crayon abb`
reads A Better Billion's lines and stations. The fetching is done with `curl`, which `nix
develop` provides.

`Crayon/Design.lean` defines what a design is made of, `Spec.lean` what a crayon is
(design, station, extras, track spacing, metre-frame origin, the tracks it removes);
`Geometry.lean` traces alignments (Euler spirals, integrated by curvature), `Frame.lean`
is the local metre frame, `Osm.lean` reads the OSM extracts, `Resolve.lean` merges a
design with its `fit.json`.

Pipeline: `lake build && .lake/build/bin/crayon <name> fit && … export && … test`.
With Nix: `nix build .#<name>` renders the GeoJSON, `nix build .#<name>-link` a link to
openrailwaymap.app that carries the gzipped GeoJSON in its URL (replace the host for
another instance), and `nix flake check` runs every crayon's smoke test. `nix build
.#through-running` (and `.#through-running-link`) puts every crayon but `jackson-heights`
into one overlay: the through-running proposals together. The overlay needs the
`geojson-overlay` branch of the OpenRailwayMap-vector fork, which patches the overlay into
the map's own tiles with the source combinators (`union`, `difference`, `geojson-layers`)
of a MapLibre GL JS fork (its `source-combinators` branch); the GeoJSON can also be pasted
into that map's overlay field.

## The crayons (`crayons/<name>/`)

Each is a directory with its design as a Lean module (the source: alignments, ties,
station, extras, and a `crayon` record naming the rest), the OpenStreetMap extracts it is
fitted against (`osm_rail.json`, `osm_roads.json`: Overpass exports, ODbL), its `fit.json`,
and its GeoJSON when exported (not committed: the outputs are on the `overlays` branch). New crayons are added to `lakefile.toml`, `Main.lean` and `flake.nix`.

- `jackson-heights` – (a separate idea, and the tool's test case; not in the combined
  overlay) reroute the LIRR Main Line from Harold interlocking along the CSX
  Fremont Secondary to a new Jackson Heights station at Roosevelt Avenue, with a
  connection to the Port Washington Branch.
- `ballpark-bayonne` – (in `seven-perth-amboy-flushing`) the Staten Island Railway's
  Richmond County Bank Ballpark station double-tracked, then over a new lift bridge across
  the Kill Van Kull to Constable Hook, on viaduct over the tank farm, beside the Constable
  Hook Industrial Track west, over Route 440, and onto the Hudson-Bergen Light Rail's Bayonne
  branch south of 22nd Street (8th Street stays on the branch).
- `empire-connection` – a double-track Empire Connection: off the West Side Line at 11th
  Avenue, under Bella Abzug Park, the east track onto Penn Station's 10C and the west one
  onto West Side Yard lead L3.
- `penn-grand-central` – through-running from Penn Station: tracks 2 and 3 on east from
  their ends at 8th Avenue, then north-east under Park Avenue into Grand Central's lower
  level (tracks 106 and 107) from the south.
- `atlantic-bergen` – the Brooklyn–Hudson County link: Atlantic Terminal, Borough Hall,
  under the East River to Fulton St–WTC, under the Hudson to Newport, up Bergen Hill in the
  reopened Bergen Arches to a transfer station under the Morris & Essex lines at Tonnelle
  Circle, onto the NJ Transit Main Line at West End.
- `hunter-flyover` – Hunter interlocking, Newark: the Raritan Valley Line connection
  carried over Northeast Corridor tracks 5, 4 and 3 onto track 2, the New York-bound side.
- `shell-flyover` – Shell interlocking, New Rochelle: the Hell Gate line connection off New
  Haven Line track 2 at the west end of the station, over tracks 1 and 3, down onto Hell
  Gate line track 1.
- `queens-flyover` – Queens interlocking, Floral Park: the Hempstead Branch's westbound
  track over the Main Line east of the station, along the north side of the station, down
  onto the Main Line's north track west of it.
- `gct-staten-island` – the Grand Central–Lower Manhattan–Staten Island link: from Grand
  Central's lower level under Park Avenue South to Union Square, Fulton St–WTC, and under
  the Upper Bay into the Staten Island Railway terminal at St. George.
- `gcm-hoboken` – the Grand Central Madison–Union Square–Hoboken link: from Grand Central
  Madison's tail tracks under Park Avenue South to Union Square, west under 4th Street to
  West 4th Street, under the Hudson to a station beneath Hoboken Terminal, and up onto the
  Morris & Essex tracks in the terminal approach.
A Better Billion (NYU Marron Institute's Transit Costs Project, 2026: twelve subway projects
over forty years, transitcosts.com/a-better-billion.html), with QueensLink one of them, is the
`a-better-billion` overlay (`nix build .#a-better-billion`), and by phase, each with the earlier
phases (`.#a-better-billion-ongoing`, the MTA projects it builds on, and `.#a-better-billion-1`
to `-4`, its decades). Its crayons are laid out along the
plan's own lines, from the ArcGIS layers behind its story map (`crayon abb`), by
`crayon plan`; `crayon fetch-osm` fetches a crayon's OSM extract.

On a local OpenRailwayMap with overlays (the `nix+overlay` deploy): each link goes through a
temporary Cloudflare tunnel, and its IPv6 link straight to the host; both will stop working
sometime (replace the host for another instance):

- [`a-better-billion-ongoing`](https://picture-islands-weapon-accent.trycloudflare.com/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-ongoing.geojson#view=11/40.7209/-73.9731) ([IPv6](http://2600-4041-5beb-bc00-bd4f-e0bc-31a6-7df3.sslip.io:8000/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-ongoing.geojson#view=11/40.7209/-73.9731)): the MTA's ongoing projects, the IBX and Second Avenue Phase 2
- [`a-better-billion-1`](https://picture-islands-weapon-accent.trycloudflare.com/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-1.geojson#view=11/40.7209/-73.9731) ([IPv6](http://2600-4041-5beb-bc00-bd4f-e0bc-31a6-7df3.sslip.io:8000/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-1.geojson#view=11/40.7209/-73.9731)): through the first decade (+ QueensLink, Utica Avenue, the 125th Street crosstown)
- [`a-better-billion-2`](https://picture-islands-weapon-accent.trycloudflare.com/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-2.geojson#view=11/40.7209/-73.9731) ([IPv6](http://2600-4041-5beb-bc00-bd4f-e0bc-31a6-7df3.sslip.io:8000/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-2.geojson#view=11/40.7209/-73.9731)): through the second decade (+ the Long Island Expressway line, Astoria–LaGuardia, the Flushing extension)
- [`a-better-billion-3`](https://picture-islands-weapon-accent.trycloudflare.com/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-3.geojson#view=11/40.7209/-73.9731) ([IPv6](http://2600-4041-5beb-bc00-bd4f-e0bc-31a6-7df3.sslip.io:8000/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-3.geojson#view=11/40.7209/-73.9731)): through the third decade (+ Second Avenue Phases 3 and 4, Southeast Queens, the Pelham extension)
- [`a-better-billion-4`](https://picture-islands-weapon-accent.trycloudflare.com/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-4.geojson#view=11/40.7209/-73.9731) ([IPv6](http://2600-4041-5beb-bc00-bd4f-e0bc-31a6-7df3.sslip.io:8000/?overlay-url=https%3A%2F%2Fraw.githubusercontent.com%2FEricson2314%2Fcrayon%2Foverlays%2Fa-better-billion-4.geojson#view=11/40.7209/-73.9731)): the whole plan (+ the IBX–Astoria extension, Hillside Avenue, the Cross Bronx Express)

With two bridges of our own, Alon Levy's 7 runs from Perth Amboy to Flushing: the
`seven-perth-amboy-flushing` overlay is the 7 through Hoboken and down the light rail's route
through Jersey City onto its Bayonne branch (`seven-hoboken`, from their plan as revised),
`ballpark-bayonne` over the Kill Van Kull onto
the Staten Island Railway, and `tottenville-perth-amboy` over the Arthur Kill (existing track
between them). The 7's cars are IRT width and the Staten Island Railway's B Division width, so
through service needs gap fillers or one gauge.

Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023: four new trunk
lines, the IBX, about two dozen subway extensions in the city and New Jersey, regional
through-running tunnels and 278 km of streetcars) is the `assume-normal-costs` overlay. A crayon
can be in several groups (`groups` in `flake.nix`), so the lines their plan shares with the others
(Second Avenue Phase 2 and the 125th Street crosstown, Hillside Avenue, the N to
LaGuardia, the IBX, the regional through-running crayons) are drawn once. Their QueensLink
leaves Queens Boulevard elsewhere, so it is a crayon of its own (`queenslink-alon`).

- `northern-boulevard-50th` – (in `assume-normal-costs`) the Northern Boulevard–50th Street
  trunk's New York part: from Port Imperial under the Hudson, under 50th Street, the East
  River and 44th Drive to Queens Plaza, then along Northern Boulevard (elevated past Citi Field
  and over Flushing Creek) to the LIRR's Broadway station.
- `seven-whitestone` – (in `assume-normal-costs`) the 7 on from its tail tracks east of
  Flushing–Main Street, north under Flushing and through the old Flushing Airport in a trench,
  then east under 14th Avenue to Whitestone at 154th Street.
- `a-jamaica` – (in `assume-normal-costs`) the A on from its tail tracks past Ozone
  Park–Lefferts Boulevard, down into a tunnel under Liberty Avenue and up the Van Wyck to a
  terminal at Sutphin Boulevard, by the Archer Avenue line's station.
- `cambria-heights` – (in `assume-normal-costs`) the E on from the Archer Avenue line's
  lower-level tail tracks east of Jamaica Center, down Merrick Boulevard and east under Linden
  Boulevard through St. Albans to Cambria Heights at 229th Street.
- `university-avenue` – a branch of the 4 off the Jerome Avenue el north of 161st Street, in
  tunnel under Ogden and University Avenues to Fordham Road, north to Kingsbridge Road and west
  to Marble Hill–225th Street.
- `one-city-line` – the 1 on from Van Cortlandt Park–242nd Street, elevated up Broadway to
  the Yonkers city line.
- `d-gun-hill` – the D on from Norwood–205th Street, in tunnel to Webster Avenue and the 2
  and 5 at Gun Hill Road.
- `six-dyre` – the 6 on from Pelham Bay Park, elevated beside the Hutchinson River Parkway
  and up Co-op City Boulevard, then in tunnel to Eastchester–Dyre Avenue on the 5.
- `ibx-bronx` – the IBX on from Roosevelt Avenue up the freight corridor to Astoria, over the
  Hell Gate Bridge on the freight track's side, and up the abandoned Port Morris Connection to
  Melrose and 161st Street–Grand Concourse.
- `seven-hoboken` – (in `seven-perth-amboy-flushing`) the 7 on from its tail tracks down 11th
  Avenue, under the Hudson and Weehawken, south under Park Avenue through the middle of Hoboken
  (14th Street, 8th Street, Hoboken Terminal beside the L), then in tunnel down the
  Hudson-Bergen Light Rail's route (Newport, Harborside, Exchange Place, Essex Street, Marin
  Boulevard, Jersey Avenue) onto its tracks north of Liberty State Park. The light rail it
  replaces, Hoboken Terminal to there, goes; the West Side Avenue branch stays (`hblr-newark`).
- `l-secaucus` – the L on from its tail tracks under 14th Street, under the Hudson to Hoboken
  Terminal (beside the 7), north under Park Avenue beside the 7 (8th Street, 14th Street) and
  along the light rail's route to Lincoln Harbor and Port Imperial, in place of the light rail
  there. The light rail's tunnel on from Port Imperial is the Northern Boulevard–50th Street
  trunk's; Alon's L through Union City to Secaucus is not drawn.
- `jersey-city-subway` – Alon's own version of the 7 in Jersey City: on from PATH south of
  Newport, under Grand Street (Marin Boulevard, Jersey Avenue) onto the Hudson-Bergen Light
  Rail north of Liberty State Park. Superseded by `seven-hoboken`'s route down the light rail's
  (its 7 no longer runs on PATH), so not in `seven-perth-amboy-flushing`.
- `gwb-route-4` – the C on from 168th Street up the 174th Street yard tracks, across the
  George Washington Bridge and elevated up Route 4 (Fort Lee, Englewood, Teaneck, Paramus,
  Saddle Brook, Elmwood Park) and Broadway to Paterson station.
- `bergenline` – a subway from Fort Lee under Anderson and Bergenline Avenues and Summit
  Avenue through Union City and Journal Square to Liberty State Park.
- `olive-trunk-nj` – the Northern Boulevard–50th Street trunk's New Jersey end: on from the
  light rail's tracks at Tonnelle Avenue (its tunnel from Port Imperial taken over), elevated
  through Secaucus to the Meadowlands and up the old Erie Main Line through Passaic and Clifton
  to Paterson.
- `hblr-newark` – a subway: the Hudson-Bergen Light Rail's West Side Avenue branch on west in
  one straight, elevated across the Hackensack and Passaic, into Newark Penn Station and
  through onto the Newark City Subway (its Penn Station loop removed). The City Subway and the
  West Side Avenue branch are redrawn as subway; their stations, and the Broad Street
  extension (left as light rail, sharing the Penn Station tracks), are not converted.
- `hblr-staten-island` – the Hudson-Bergen Light Rail's Bayonne branch on from 8th Street
  over the Bayonne Bridge to Port Richmond.
- `six-path` – the 6 from Brooklyn Bridge–City Hall west under Park Place to a new,
  east–west World Trade Center station under Barclay Street and straight on into PATH's
  downtown tubes, in place of PATH's World Trade Center loop and its station. PATH
  deinterlined, as revised from Alon's plan (each pair of tubes one service, none sharing
  track): the 6 through the downtown tubes to Exchange Place, Newport and Hoboken; the uptown
  tubes a 33rd Street–Hoboken shuttle that stub-ends at Hoboken (Newport has the 7, so it no
  longer runs on to Journal Square); Newark–Journal Square–Grove Street stub-ending at
  Exchange Place. The junction tracks between them are kept for moves and emergencies, out
  of revenue service (drawn as service track). Not drawable on existing track, and said in
  the module: the Newark line has no platforms of its own at Exchange Place (its tracks join
  the 6's just west of the station), and the 6 and the shuttle share Hoboken Terminal's
  throat.
- `queenslink-alon` – their QueensLink: the M off the Queens Boulevard locals east of Forest
  Hills–71st Avenue, in a new tunnel south-west to Metropolitan Avenue and Union Turnpike, onto
  the Rockaway Beach Branch in Forest Park (Myrtle Avenue) and from there as `queenslink` onto
  the Rockaway Line, taking all the Rockaway service.
- `utica-third-avenue` – Utica–3rd Avenue: off the Eighth Avenue locals south of 125th
  Street, under Central Park, Third Avenue and Houston Street, across the East River to
  Williamsburg and Bushwick, and down Utica Avenue to Kings Plaza.
- `nostrand-sheepshead` – the 2 on from Flatbush Avenue–Brooklyn College under Nostrand
  Avenue to Sheepshead Bay and Kingsborough Community College.
- `canarsie-pier` – the L on from Canarsie–Rockaway Parkway under Rockaway Parkway to
  Canarsie Pier.
- `gateway-center` – the 3 on from New Lots Avenue, elevated over Livonia Yard, to the
  Gateway Center mall.
- `red-hook` – the 1 on from South Ferry under the harbour to Red Hook.
- `r-staten-island` – the R on from Bay Ridge–95th Street under the Narrows to Grasmere on
  the Staten Island Railway.
- Streetcars, in their own lanes down the middle of the street (`kind := .tram`; the
  map's black-and-white dotted lines), with stops about every 400 m:
  - `streetcar-86th-street` – Manhattan's 86th Street crosstown, from Riverside Drive through
    the Central Park transverse to East End Avenue.
  - `streetcar-queensboro-bridge` – from Lexington Avenue along East 60th Street and over the
    Queensboro Bridge's north outer roadway to Queens Plaza, where the Queens lines carry on.
  - `streetcar-brooklyn-bridge` – the elevated trunk over the Brooklyn Bridge, from a terminal
    on the Manhattan ramp by Park Row to the foot of the Brooklyn ramps, where the Brooklyn
    branches part.
  - `streetcar-14th-street` – from Tenth Avenue along 14th Street and down Avenue D to a
    terminal loop by Columbia Street, Delancey Street and Baruch Drive on the Lower East Side.
  - `streetcar-pennsylvania-avenue` – from Broadway Junction along Atlantic Avenue and
    down Pennsylvania Avenue to Gateway Center.
  - `streetcar-red-hook` – a branch of the Brooklyn Bridge trunk: from the bridge down
    Adams Street and Boerum Place, along Atlantic Avenue and down Columbia Street to Red
    Hook.
  - `streetcar-bay-ridge-86th-street` – from Bay Ridge along 86th Street and Avenue U to Kings Plaza.
  - `streetcar-flushing-avenue` – a branch of the Brooklyn Bridge trunk: from the bridge
    along Sands Street and Flushing Avenue, and along Grand Avenue in Queens to Queens
    Boulevard.
  - `streetcar-flatbush-avenue` – a branch of the Brooklyn Bridge trunk: from the bridge
    down Flatbush Avenue Extension and Flatbush Avenue to Kings Plaza.
  - `streetcar-church-avenue` – from 4th Avenue along 39th Street, Church Avenue and Linden
    Boulevard, and North Conduit Avenue into Queens to Howard Beach–JFK Airport.
  - `streetcar-kings-highway` – from Shore Road along Bay Ridge Parkway, Kings Highway and
    Flatlands Avenue, up Fountain Avenue to Linden Boulevard.
  - `streetcar-tremont-avenue` – Tremont Avenue, from West 181st Street over the Washington
    Bridge and the length of Tremont Avenue to Throgs Neck.
  - `streetcar-fordham-pelham` – from West 207th Street over the University Heights Bridge,
    along Fordham Road and Pelham Parkway to Pelham Bay.
  - `streetcar-gun-hill-road` – from 238th Street by Mosholu Parkway and Gun Hill Road to
    Co-op City and Pelham Parkway.
  - `streetcar-webster-avenue` – down Webster Avenue from Gun Hill Road and by Brook Avenue
    to 149th Street.
  - `streetcar-grand-concourse` – the Grand Concourse, Mosholu Parkway to 138th Street.
  - `streetcar-third-avenue-bronx` – down Third Avenue from Fordham Plaza over the Third
    Avenue Bridge to 125th Street.
  - `streetcar-southern-boulevard` – Southern Boulevard from Fordham Road and Hunts Point
    Avenue to the Hunts Point markets.
  - `streetcar-whitestone` – East 177th Street from West Farms through Parkchester to the
    Bronx–Whitestone Bridge.
  - `streetcar-161st-street` – from 155th Street over the Macombs Dam Bridge along 161st and
    163rd Streets to Hunts Point Avenue.
  - `streetcar-170th-street` – from the Washington Bridge along 170th and 169th Streets to
    Whitlock Avenue.
  - `streetcar-149th-street` – from 145th Street over its bridge along 149th Street.
  - `streetcar-kingsbridge-road` – Kingsbridge Road from Marble Hill to Fordham Road.
  - `streetcar-union-turnpike` – Union Turnpike from Kew Gardens to Lakeville Road at the
    city line.
  - `streetcar-queens-boulevard` – the Queensboro Bridge streetcar on from Queens Plaza, under
    the 7 and down Queens Boulevard to Briarwood and along Hillside Avenue to Sutphin
    Boulevard, Jamaica.
  - `streetcar-junction-boulevard` – from LaGuardia Airport down 94th Street and Junction
    Boulevard to Queens Boulevard, and down Woodhaven Boulevard to Forest Park.
  - `streetcar-college-point` – from College Point down College Point Boulevard to
    Flushing–Main Street, and across Flushing Meadows along the Horace Harding Expressway to
    Junction Boulevard.
  - `streetcar-main-street` – the Bronx–Whitestone Bridge streetcar on from the bridge's
    Queens end into Flushing, and down Main Street to Queens Boulevard at Briarwood.
  - `streetcar-kissena-boulevard` – from Flushing–Main Street down Kissena and Parsons
    Boulevards to Jamaica Center.
  - `streetcar-lefferts-boulevard` – from Kew Gardens–Union Turnpike down Lefferts Boulevard to
    the AirTrain's Lefferts Boulevard station at JFK.
  - `streetcar-sutphin-boulevard` – from Hillside Avenue down Sutphin Boulevard past Jamaica
    station, through South Jamaica and along the JFK Expressway to JFK's Terminals 5 and 7.
  - `streetcar-merrick-boulevard` – from Jamaica Center down Merrick Boulevard through St.
    Albans and Springfield Gardens to Laurelton at the city line.
  - `streetcar-rosedale` – from Jamaica Center down Guy R. Brewer Boulevard and along 147th
    Avenue through Rosedale to the Green Acres Mall.

- `queenslink` – (in `a-better-billion`) QueensLink: the M train
  from the Queens Boulevard locals east of 63rd Drive, in tunnel under 67th Avenue, down the
  abandoned Rockaway Beach Branch (Metropolitan Avenue, Jamaica Avenue, Atlantic Avenue,
  Liberty Avenue) onto the IND Rockaway Line, taking all the Rockaway service; the A's
  connection down from Liberty Avenue goes, and the A runs to Lefferts Boulevard only.
- `utica-avenue` – (in `a-better-billion`) the 5 train off the Eastern Parkway Line's
  express level west of Utica Avenue, under Utica Avenue to Kings Plaza.
- `second-avenue-phase-2` – (in `a-better-billion`) the Q on from the tail tracks north of
  96th Street, up Second Avenue and west under 125th Street to Lexington and Park Avenues.
- `crosstown-125th-street` – (in `a-better-billion`) the Q on from Phase 2's tail tracks
  under 125th Street to Broadway.
- `second-avenue-phase-3` – (in `a-better-billion`) south from the 63rd Street lines under
  Second Avenue to Houston Street, with a connection from the IND 63rd Street Line.
- `second-avenue-phase-4` – (in `a-better-billion`) on from Houston Street under Chrystie
  Street and the Bowery onto the Nassau Street Line south of Chambers Street.
- `newtown-west-shore` – the Newtown–West Shore tunnel: off the Northern Branch at North
  Bergen under the Palisades and the Hudson to Weehawken, 10th Avenue–44th Street, Times
  Square and Grand Central, under the East River to Hunters Point, and up onto the LIRR
  Montauk Branch at Blissville.
- `ibx` – (in `a-better-billion`) the Interborough Express, which the plan builds on: two
  light-rail tracks beside the freight tracks of the LIRR Bay Ridge Branch and the CSX
  Fremont Secondary, from Brooklyn Army Terminal to Roosevelt Avenue, nineteen stations.
- `ibx-astoria` – (in `a-better-billion`) the IBX-Astoria Extension: on from Roosevelt
  Avenue up the Fremont Secondary (Northern Boulevard), in tunnel under the Hell Gate line
  to Steinway and west under Astoria Boulevard to 31st Street.
- `long-island-expressway` – (in `a-better-billion`) the Queens Super-Express: on from the
  63rd Street Line where it turns for Queens Boulevard, under Sunnyside Yard, beside the LIRR
  Main Line through Woodside and Elmhurst, then under the Long Island Expressway to 188th
  Street.
- `astoria-laguardia` – (in `a-better-billion`) the N and W on from Astoria–Ditmars
  Boulevard, elevated along 19th Avenue to LaGuardia's Terminals A, B and C.
- `flushing-extension` – (in `a-better-billion`) the 7 on from its tail tracks past
  Flushing–Main Street, under Roosevelt Avenue to 149th Street and 162nd Street.
- `southeast-queens` – (in `a-better-billion`) the Southeast Line: the E off the Archer
  Avenue line's tail tracks onto the LIRR Atlantic Branch's right of way to Springfield
  Boulevard, with a third track on the Montauk Branch for the LIRR trains that leave it.
- `pelham-extension` – (in `a-better-billion`) the 6 on from Pelham Bay Park, elevated, over
  the Northeast Corridor at Erskine Place to Bartow Avenue in Co-op City.
- `hillside-avenue` – (in `a-better-billion`) the F on from the tail tracks east of Jamaica–179th
  Street, under Hillside Avenue to Springfield Boulevard–Queens Village.
- `cross-bronx-express` – (in `a-better-billion`) a new line across the north Bronx, in
  tunnel from Broadway at Marble Hill along Fordham Road and Pelham Parkway to Co-op City South.
- `tottenville-perth-amboy` – (in `seven-perth-amboy-flushing`) the Staten Island Railway on from
  Tottenville over the Arthur Kill on a lift bridge, and under Smith Street to a terminal at NJ
  Transit's Perth Amboy station on the North Jersey Coast Line.
- `tenafly-nyack` – commuter rail back on the Erie's Northern Branch: on from the Northern
  Branch track at Tenafly up the old right of way through Cresskill, Demarest, Closter, Norwood
  and Northvale, over the state line to Tappan and Sparkill, and along the old Nyack line
  through Piermont and Grand View to Nyack (an idea Alon Levy mentions in passing in "The
  Northern Branch Extension is a Waste", Pedestrian Observations, 2016).
