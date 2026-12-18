# Working notes for agents

Read `README.md` first: it says what the tool and the crayons are. This file is what a
fresh session needs beyond that.

## State (2026-09-22)

Nine crayons, all passing `crayon <name> test` and `nix flake check`. `jackson-heights` is
the tool's test case and a separate idea; the other eight are the Effective Transit
Alliance's through-running proposals (etany.org: "Modernizing New York Commuter Rail",
"Through-Running: First Connections", "Penn Station Can Handle the Load") and are merged by
`nix build .#through-running`. From those reports, not yet drawn: the Sunnyside / Queens
Junction transfer station, Astoria station, and the Mott Haven, Kearny Connection and
Roseville grade separations.

## How work goes

- Design lives in `crayons/<name>/<Name>.lean`; numbers marked `.fit` are solved by
  `crayon <name> fit` into `fit.json`; `export` writes the GeoJSON; `test` checks the ties.
  Run all three after any change and commit the design with its `fit.json`. The GeoJSON is
  not committed on `main` (it is ignored): `nix build .#overlays` builds every output, and
  they are kept on the `overlays` branch (its worktree is `~/src/effective-transit-alliance/
  crayon-overlays`), for maps to load by URL.
- Planning a route: pick tangent points through the stops, compute tangent lengths and arcs
  by hand, or along a guide line with `crayon plan <spec.json>`, leave the last straight and
  curve `.fit`. Keep stops on straights, about 125 m clear of a curve either side for a 250 m
  platform.
- OSM data: `osm_rail.json` is an Overpass `out geom` export of `way["railway"~"^(rail|
  light_rail|subway)$"]` over a bbox (`crayon fetch-osm`, which adds disused, abandoned,
  construction and proposed lines). Overpass needs a user agent (`-A crayon-tool/1`) and
  retries on 429. Tracks are identified by `railway:track_ref`.
- Level changes (`levels`) mark tunnel / surface / bridge; the map's bridge style needs
  `way_length` on the feature, which export adds.
- New crayons are registered in `lakefile.toml`, `Main.lean`, `flake.nix` and the README.
- Commits: markdown with backticks, blank lines between bullets, trailer
  `Assisted-by: Claude Code`, no session link. Stage by path, never `git add -A`.
- Never open PRs or act on GitHub as the user; prepare branches and hand over commands.

## Rendering to check work

The map is the fork at `~/src/effective-transit-alliance/OpenRailwayMap-vector/` (bare
`.git` with worktrees; `nix+overlay` is the local deploy branch, `geojson-overlay` the
overlay feature branch for upstream). It runs as NixOS container `orm` at
http://10.233.2.2:8000 with the US Northeast extract; changing it needs sudo
(`sudo nixos-container update orm --flake .#container` in the `nix+overlay` worktree).

To screenshot an overlay without a browser: run `tools/render-proxy.py <path to the
nix+overlay/proxy dir>` (serves the fork's UI on 8768 against the container's tiles),
then `tools/render.sh <crayon> <output basename> <zoom/lat/lon> [suffix]`. Needs
`python3.withPackages (ps: [ps.websockets])` and `chromium`, e.g.

    nix shell --impure --expr 'let p = import (builtins.getFlake "nixpkgs") { system = builtins.currentSystem; }; in { py = p.python3.withPackages (ps: [ps.websockets]); inherit (p) chromium; }' py chromium

For 2× resolution edit `render-cdp.py`'s window size and add `--force-device-scale-factor=2`.

## Known rough edges

- Jackson Heights' station fit can oscillate between two states; rerunning `fit` settles it.
- `flake.nix` pins nixpkgs until `lean4` is in the binary cache on nixos-unstable (see the
  TODO there).
- The ramps of the flyover crayons are drawn at grade either side of the bridge pieces.
- The combined overlay's link is ~340 KB; pasting the GeoJSON into the map's overlay box is
  the easier way to load it.
