{
  description = "Railway crayons: alignments fitted to OpenStreetMap, rendered as OpenRailwayMap overlays";

  # TODO: pinned (2026-09-21) to a nixpkgs revision whose lean4 is in the binary cache,
  # because nixos-unstable at the time had been evaluated before lean4 built. Once
  #   nix path-info --store https://cache.nixos.org github:NixOS/nixpkgs/nixos-unstable#lean4
  # succeeds, change this back to "github:NixOS/nixpkgs/nixos-unstable" and run
  # `nix flake update`.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/35e212742ceab4ae1dcfbfd9039a39215c816e8e";

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAll = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # the crayons: a directory under crayons/ each, with the design module, the OSM
      # extracts, fit.json and the output. `output` is the GeoJSON's file name; `view` the
      # link's map view; `groups` the combined overlays it is part of; `phase`, in A
      # Better Billion, the decade it is built in (0 for the MTA's ongoing projects).
      crayons = {
        jackson-heights = {
          output = "lirr_reroute.geojson";
          view = "13/40.745/-73.9";
        };
        ballpark-bayonne = {
          output = "ballpark_bayonne.geojson";
          view = "14/40.652/-74.097";
          groups = [ "seven-perth-amboy-flushing" ];
        };
        empire-connection = {
          output = "empire_connection.geojson";
          view = "15.5/40.7545/-73.9965";
          groups = [ "through-running" "assume-normal-costs" ];
        };
        penn-grand-central = {
          output = "penn_grand_central.geojson";
          view = "14.6/40.7515/-73.983";
          groups = [ "through-running" "assume-normal-costs" ];
        };
        atlantic-bergen = {
          output = "atlantic_bergen.geojson";
          view = "12.3/40.715/-74.02";
          groups = [ "through-running" "assume-normal-costs" ];
        };
        hunter-flyover = {
          output = "hunter_flyover.geojson";
          view = "16.2/40.7142/-74.1855";
          groups = [ "through-running" ];
        };
        shell-flyover = {
          output = "shell_flyover.geojson";
          view = "16.2/40.908/-73.788";
          groups = [ "through-running" ];
        };
        queens-flyover = {
          output = "queens_flyover.geojson";
          view = "15.5/40.7245/-73.703";
          groups = [ "through-running" ];
        };
        gct-staten-island = {
          output = "gct_staten_island.geojson";
          view = "12.2/40.70/-74.02";
          groups = [ "through-running" "assume-normal-costs" ];
        };
        gcm-hoboken = {
          output = "gcm_hoboken.geojson";
          view = "13.4/40.738/-74.005";
          groups = [ "through-running" "assume-normal-costs" ];
        };
        queenslink = {
          output = "queenslink.geojson";
          view = "13.4/40.703/-73.851";
          groups = [ "a-better-billion" ];
          phase = 1;
        };
        canarsie-pier = {
          output = "canarsie_pier.geojson";
          view = "14.6/40.638/-73.895";
          groups = [ "assume-normal-costs" ];
        };
        gateway-center = {
          output = "gateway_center.geojson";
          view = "15/40.659/-73.876";
          groups = [ "assume-normal-costs" ];
        };
        nostrand-sheepshead = {
          output = "nostrand_sheepshead.geojson";
          view = "13.4/40.606/-73.943";
          groups = [ "assume-normal-costs" ];
        };
        red-hook = {
          output = "red_hook.geojson";
          view = "14/40.687/-74.006";
          groups = [ "assume-normal-costs" ];
        };
        r-staten-island = {
          output = "r_staten_island.geojson";
          view = "13.8/40.609/-74.057";
          groups = [ "assume-normal-costs" ];
        };
        utica-third-avenue = {
          output = "utica_third_avenue.geojson";
          view = "12.2/40.722/-73.955";
          groups = [ "assume-normal-costs" ];
        };
        utica-avenue = {
          output = "utica_avenue.geojson";
          view = "13.3/40.639/-73.929";
          groups = [ "a-better-billion" ];
          phase = 1;
        };
        second-avenue-phase-2 = {
          output = "second_avenue_phase_2.geojson";
          view = "14.2/40.797/-73.938";
          groups = [ "a-better-billion" "assume-normal-costs" ];
          phase = 0;
        };
        crosstown-125th-street = {
          output = "crosstown_125th_street.geojson";
          view = "14.6/40.810/-73.948";
          groups = [ "a-better-billion" "assume-normal-costs" ];
          phase = 1;
        };
        second-avenue-phase-3 = {
          output = "second_avenue_phase_3.geojson";
          view = "13.6/40.744/-73.976";
          groups = [ "a-better-billion" ];
          phase = 3;
        };
        second-avenue-phase-4 = {
          output = "second_avenue_phase_4.geojson";
          view = "14.6/40.716/-73.998";
          groups = [ "a-better-billion" ];
          phase = 3;
        };
        ibx = {
          output = "ibx.geojson";
          view = "12.2/40.685/-73.955";
          groups = [ "a-better-billion" "assume-normal-costs" ];
          phase = 0;
        };
        ibx-astoria = {
          output = "ibx_astoria.geojson";
          view = "14.2/40.759/-73.905";
          groups = [ "a-better-billion" ];
          phase = 4;
        };
        long-island-expressway = {
          output = "long_island_expressway.geojson";
          view = "12.6/40.742/-73.862";
          groups = [ "a-better-billion" ];
          phase = 2;
        };
        astoria-laguardia = {
          output = "astoria_laguardia.geojson";
          view = "13.8/40.774/-73.890";
          groups = [ "a-better-billion" "assume-normal-costs" ];
          phase = 2;
        };
        flushing-extension = {
          output = "flushing_extension.geojson";
          view = "14.6/40.762/-73.816";
          groups = [ "a-better-billion" ];
          phase = 2;
        };
        hillside-avenue = {
          output = "hillside_avenue.geojson";
          view = "14/40.722/-73.761";
          groups = [ "a-better-billion" "assume-normal-costs" ];
          phase = 4;
        };
        pelham-extension = {
          output = "pelham_extension.geojson";
          view = "14.6/40.860/-73.828";
          groups = [ "a-better-billion" ];
          phase = 3;
        };
        cross-bronx-express = {
          output = "cross_bronx_express.geojson";
          view = "13.2/40.863/-73.870";
          groups = [ "a-better-billion" ];
          phase = 4;
        };
        southeast-queens = {
          output = "southeast_queens.geojson";
          view = "13.6/40.688/-73.773";
          groups = [ "a-better-billion" ];
          phase = 3;
        };
        newtown-west-shore = {
          output = "newtown_west_shore.geojson";
          view = "12.6/40.757/-73.985";
          groups = [ "assume-normal-costs" ];
        };
        tottenville-perth-amboy = {
          output = "tottenville_perth_amboy.geojson";
          view = "14.6/40.509/-74.262";
          groups = [ "seven-perth-amboy-flushing" ];
        };
        university-avenue = {
          output = "university_avenue.geojson";
          view = "13.6/40.852/-73.915";
          groups = [ "assume-normal-costs" ];
        };
        one-city-line = {
          output = "one_city_line.geojson";
          view = "14.6/40.900/-73.897";
          groups = [ "assume-normal-costs" ];
        };
        d-gun-hill = {
          output = "d_gun_hill.geojson";
          view = "15.4/40.875/-73.871";
          groups = [ "assume-normal-costs" ];
        };
        six-dyre = {
          output = "six_dyre.geojson";
          view = "14/40.870/-73.827";
          groups = [ "assume-normal-costs" ];
        };
        ibx-bronx = {
          output = "ibx_bronx.geojson";
          view = "12.8/40.788/-73.912";
          groups = [ "assume-normal-costs" ];
        };
        northern-boulevard-50th = {
          output = "northern_boulevard_50th.geojson";
          view = "12.4/40.760/-73.905";
          groups = [ "assume-normal-costs" ];
        };
        seven-whitestone = {
          output = "seven_whitestone.geojson";
          view = "14/40.775/-73.828";
          groups = [ "assume-normal-costs" ];
        };
        a-jamaica = {
          output = "a_jamaica.geojson";
          view = "15/40.692/-73.815";
          groups = [ "assume-normal-costs" ];
        };
        cambria-heights = {
          output = "cambria_heights.geojson";
          view = "13.6/40.696/-73.765";
          groups = [ "assume-normal-costs" ];
        };
        seven-hoboken = {
          output = "seven_hoboken.geojson";
          view = "14/40.748/-74.016";
          groups = [ "assume-normal-costs" "seven-perth-amboy-flushing" ];
        };
        l-secaucus = {
          output = "l_secaucus.geojson";
          view = "13.4/40.752/-74.035";
          groups = [ "assume-normal-costs" ];
        };
        jersey-city-subway = {
          output = "jersey_city_subway.geojson";
          view = "14.6/40.716/-74.046";
          groups = [ "assume-normal-costs" "seven-perth-amboy-flushing" ];
        };
        gwb-route-4 = {
          output = "gwb_route_4.geojson";
          view = "12/40.89/-74.05";
          groups = [ "assume-normal-costs" ];
        };
        bergenline = {
          output = "bergenline.geojson";
          view = "12.4/40.78/-74.02";
          groups = [ "assume-normal-costs" ];
        };
        olive-trunk-nj = {
          output = "olive_trunk_nj.geojson";
          view = "12.2/40.85/-74.09";
          groups = [ "assume-normal-costs" ];
        };
        hblr-newark = {
          output = "hblr_newark.geojson";
          view = "13.4/40.724/-74.12";
          groups = [ "assume-normal-costs" ];
        };
        hblr-staten-island = {
          output = "hblr_staten_island.geojson";
          view = "14.2/40.646/-74.135";
          groups = [ "assume-normal-costs" ];
        };
        six-path = {
          output = "six_path.geojson";
          view = "15.5/40.7135/-74.012";
          groups = [ "assume-normal-costs" ];
        };
        queenslink-alon = {
          output = "queenslink_alon.geojson";
          view = "13.6/40.704/-73.848";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-86th-street = {
          output = "streetcar_86th_street.geojson";
          view = "14.2/40.783/-73.963";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-queensboro-bridge = {
          output = "streetcar_queensboro_bridge.geojson";
          view = "14.4/40.757/-73.954";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-brooklyn-bridge = {
          output = "streetcar_brooklyn_bridge.geojson";
          view = "15/40.7062/-73.9968";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-14th-street = {
          output = "streetcar_14th_street.geojson";
          view = "14/40.731/-73.990";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-pennsylvania-avenue = {
          output = "streetcar_pennsylvania_avenue.geojson";
          view = "14/40.663/-73.891";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-kings-highway = {
          output = "streetcar_kings_highway.geojson";
          view = "12.6/40.625/-73.955";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-church-avenue = {
          output = "streetcar_church_avenue.geojson";
          view = "12.8/40.655/-73.92";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-flatbush-avenue = {
          output = "streetcar_flatbush_avenue.geojson";
          view = "12.8/40.66/-73.96";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-flushing-avenue = {
          output = "streetcar_flushing_avenue.geojson";
          view = "12.8/40.71/-73.94";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-bay-ridge-86th-street = {
          output = "streetcar_bay_ridge_86th_street.geojson";
          view = "12.8/40.605/-73.97";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-red-hook = {
          output = "streetcar_red_hook.geojson";
          view = "14.3/40.687/-73.997";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-kingsbridge-road = {
          output = "streetcar_kingsbridge_road.geojson";
          view = "14/40.868/-73.9";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-149th-street = {
          output = "streetcar_149th_street.geojson";
          view = "14/40.818/-73.92";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-170th-street = {
          output = "streetcar_170th_street.geojson";
          view = "14/40.84/-73.905";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-161st-street = {
          output = "streetcar_161st_street.geojson";
          view = "14/40.826/-73.91";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-whitestone = {
          output = "streetcar_whitestone.geojson";
          view = "13.2/40.83/-73.845";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-southern-boulevard = {
          output = "streetcar_southern_boulevard.geojson";
          view = "13/40.83/-73.885";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-third-avenue-bronx = {
          output = "streetcar_third_avenue_bronx.geojson";
          view = "13/40.835/-73.905";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-grand-concourse = {
          output = "streetcar_grand_concourse.geojson";
          view = "13/40.85/-73.905";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-webster-avenue = {
          output = "streetcar_webster_avenue.geojson";
          view = "13/40.85/-73.895";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-gun-hill-road = {
          output = "streetcar_gun_hill_road.geojson";
          view = "13/40.875/-73.86";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-fordham-pelham = {
          output = "streetcar_fordham_pelham.geojson";
          view = "12.8/40.86/-73.87";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-tremont-avenue = {
          output = "streetcar_tremont_avenue.geojson";
          view = "12.6/40.845/-73.86";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-union-turnpike = {
          output = "streetcar_union_turnpike.geojson";
          view = "13.3/40.7337/-73.7650";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-queens-boulevard = {
          output = "streetcar_queens_boulevard.geojson";
          view = "13.2/40.7278/-73.8756";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-junction-boulevard = {
          output = "streetcar_junction_boulevard.geojson";
          view = "13.8/40.7392/-73.8665";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-college-point = {
          output = "streetcar_college_point.geojson";
          view = "14.3/40.7580/-73.8472";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-main-street = {
          output = "streetcar_main_street.geojson";
          view = "13.6/40.7477/-73.8241";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-kissena-boulevard = {
          output = "streetcar_kissena_boulevard.geojson";
          view = "14.1/40.7310/-73.8150";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-lefferts-boulevard = {
          output = "streetcar_lefferts_boulevard.geojson";
          view = "14.2/40.6879/-73.8260";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-sutphin-boulevard = {
          output = "streetcar_sutphin_boulevard.geojson";
          view = "14.0/40.6759/-73.7944";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-merrick-boulevard = {
          output = "streetcar_merrick_boulevard.geojson";
          view = "14.1/40.6897/-73.7656";
          groups = [ "assume-normal-costs" ];
        };
        streetcar-rosedale = {
          output = "streetcar_rosedale.geojson";
          view = "14.0/40.6809/-73.7618";
          groups = [ "assume-normal-costs" ];
        };
        tenafly-nyack = {
          output = "tenafly_nyack.geojson";
          view = "12/41.00/-73.94";
        };
      };

      # the crayons' groups, each also one combined overlay: the Effective Transit Alliance's
      # through-running proposals, and A Better Billion (NYU Marron Institute) with QueensLink
      # in it (`jackson-heights`, a separate idea and the tool's test case, is in neither)
      # A Better Billion also by phase: each overlay has its phase's crayons and the earlier
      # phases' (`a-better-billion-ongoing`, `a-better-billion-1` to `-4`; the whole plan is
      # `a-better-billion`)
      groups = {
        through-running = {
          view = "11.2/40.71/-74.0";
          crayons = members "through-running";
        };
        a-better-billion = {
          view = "11/40.74/-73.9";
          crayons = members "a-better-billion";
        };
        # the 7 from Perth Amboy to Flushing: Alon Levy's 7 to Hoboken and Jersey City (onto the
        # light rail's Bayonne branch), our Kill Van Kull bridge onto the Staten Island Railway, and
        # our Arthur Kill bridge to Perth Amboy; between them, existing track
        seven-perth-amboy-flushing = {
          view = "10.6/40.62/-74.05";
          crayons = members "seven-perth-amboy-flushing";
        };
        # Alon Levy's "Assume Normal Costs: An Update" (Pedestrian Observations, 2023)
        assume-normal-costs = {
          view = "10.5/40.75/-73.95";
          crayons = members "assume-normal-costs";
        };
      }
      // lib.listToAttrs (
        map (phase: {
          name = "a-better-billion-${if phase == 0 then "ongoing" else toString phase}";
          value = {
            view = "11/40.74/-73.9";
            crayons = lib.filter (name: crayons.${name}.phase <= phase) (members "a-better-billion");
          };
        }) (lib.range 0 4)
      );
      members = group: lib.attrNames (lib.filterAttrs (_: c: lib.elem group (c.groups or [ ])) crayons);

      # the tool's source (with the crayons' design modules), without outputs and scratch
      toolSrc = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions (
          [
            ./lakefile.toml
            ./lake-manifest.json
            ./lean-toolchain
            ./Crayon
            ./Main.lean
          ]
          ++ lib.mapAttrsToList (
            name: _: lib.fileset.fileFilter (f: f.hasExt "lean") (./crayons + "/${name}")
          ) crayons
        );
      };
    in
    {
      packages = forAll (
        pkgs:
        let
          # the tool: `crayon <name> fit|export|test`
          crayon = pkgs.stdenv.mkDerivation {
            name = "crayon";
            src = toolSrc;
            nativeBuildInputs = [ pkgs.lean4 ];
            buildPhase = ''
              export HOME=$TMPDIR
              lake build
            '';
            installPhase = ''
              mkdir -p $out/bin
              cp .lake/build/bin/crayon $out/bin/
            '';
          };
          # per crayon: the GeoJSON rendered from the committed design and fit, and its link
          # (nothing is hosted: the GeoJSON is in the URL, and can also be pasted into the map's
          # overlay field; replace the host for another instance)
          perCrayon =
            name: c:
            let
              dir = ./crayons + "/${name}";
              platforms = dir + "/osm_platforms.json";
              nodes = dir + "/osm_nodes.json";
              geojson = pkgs.runCommand "${name}-${c.output}" { } (
                ''
                  mkdir -p crayons/${name}
                  cp ${dir}/fit.json ${dir}/osm_rail.json crayons/${name}/
                ''
                # the existing platforms its stations are grouped with, if it has them
                + lib.optionalString (builtins.pathExists platforms) ''
                  cp ${dir}/osm_platforms.json crayons/${name}/
                ''
                # the buffer stops and switches by its ties, if it has them
                + lib.optionalString (builtins.pathExists nodes) ''
                  cp ${dir}/osm_nodes.json crayons/${name}/
                ''
                + ''
                  ${crayon}/bin/crayon ${name} export
                  cp crayons/${name}/${c.output} $out
                ''
              );
            in
            {
              ${name} = geojson;
              "${name}-link" = link pkgs name c.view geojson;
            };
          # the link: openrailwaymap.app with the gzipped GeoJSON in its URL
          link =
            pkgs: name: view: geojson:
            pkgs.runCommand "${name}.link" { nativeBuildInputs = [ pkgs.jq ]; } ''
              packed=$(gzip -c -n ${geojson} | base64 -w0 | jq -sRr @uri)
              printf 'https://openrailwaymap.app/?overlay-base64=%s#view=${view}' "$packed" > $out
            '';
          perCrayonPackages = lib.concatMapAttrs perCrayon crayons;
          # a group's combined overlay: its crayons' overlays merged per tile layer, their
          # `added` features concatenated and their `removed` ones joined (without repeats, by
          # `id`); either collection left out when empty
          combinedGeojson =
            name:
            pkgs.runCommand "${name}.geojson" { nativeBuildInputs = [ pkgs.jq ]; } ''
              jq -s 'def collection($k; $fs): if $fs == [] then {} else {($k): {type: "FeatureCollection", features: $fs}} end; reduce (.[] | to_entries[]) as $l ({}; .[$l.key].added += ($l.value.added.features // []) | .[$l.key].removed += ($l.value.removed.features // [])) | map_values(collection("added"; .added) + collection("removed"; .removed | unique_by(.id)))' \
                ${lib.concatMapStringsSep " " (c: "${perCrayonPackages.${c}}") groups.${name}.crayons} > $out
            '';
          perGroup = name: g: {
            ${name} = combinedGeojson name;
            "${name}-link" = link pkgs name g.view (combinedGeojson name);
          };
          # every crayon's overlay and every group's, `<name>.geojson` each: what the `overlays`
          # branch holds, for maps to load by URL
          all = pkgs.runCommand "overlays" { } (
            "mkdir $out\n"
            + lib.concatMapStrings (name: "cp ${perCrayonPackages.${name}} $out/${name}.geojson\n") (
              lib.attrNames crayons
            )
            + lib.concatMapStrings (name: "cp ${combinedGeojson name} $out/${name}.geojson\n") (
              lib.attrNames groups
            )
          );
        in
        {
          inherit crayon;
          overlays = all;
        }
        // lib.concatMapAttrs perGroup groups
        // perCrayonPackages
      );

      # the smoke test per crayon: every tie holds in the rendered GeoJSON
      checks = forAll (
        pkgs:
        let
          p = self.packages.${pkgs.system};
        in
        lib.concatMapAttrs (
          name: c:
          let
            dir = ./crayons + "/${name}";
          in
          {
            "${name}-ties" = pkgs.runCommand "${name}-ties" { } ''
              mkdir -p crayons/${name}
              cp ${dir}/fit.json ${dir}/osm_rail.json crayons/${name}/
              cp ${p.${name}} crayons/${name}/${c.output}
              ${p.crayon}/bin/crayon ${name} test
              touch $out
            '';
          }
        ) crayons
      );

      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.lean4
            pkgs.jq
            # `crayon fetch-osm` and `crayon abb` fetch with it
            pkgs.curl
          ];
        };
      });

      formatter = forAll (
        pkgs:
        pkgs.treefmt.withConfig {
          runtimeInputs = [ pkgs.gitMinimal ];
          settings.formatter.nixfmt = {
            command = lib.getExe pkgs.nixfmt;
            includes = [ "*.nix" ];
          };
        }
      );
    };
}
