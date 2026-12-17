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
      # link's map view.
      crayons = {
        jackson-heights = {
          output = "lirr_reroute.geojson";
          view = "13/40.745/-73.9";
        };
        empire-connection = {
          output = "empire_connection.geojson";
          view = "15.5/40.7545/-73.9965";
        };
        penn-grand-central = {
          output = "penn_grand_central.geojson";
          view = "14.6/40.7515/-73.983";
        };
        atlantic-bergen = {
          output = "atlantic_bergen.geojson";
          view = "12.3/40.715/-74.02";
        };
        hunter-flyover = {
          output = "hunter_flyover.geojson";
          view = "16.2/40.7142/-74.1855";
        };
        shell-flyover = {
          output = "shell_flyover.geojson";
          view = "16.2/40.908/-73.788";
        };
        queens-flyover = {
          output = "queens_flyover.geojson";
          view = "15.5/40.7245/-73.703";
        };
        gct-staten-island = {
          output = "gct_staten_island.geojson";
          view = "12.2/40.70/-74.02";
        };
        gcm-hoboken = {
          output = "gcm_hoboken.geojson";
          view = "13.4/40.738/-74.005";
        };
        queenslink = {
          output = "queenslink.geojson";
          view = "13.4/40.703/-73.851";
        };
      };

      # the through-running proposals together, as one overlay (`jackson-heights`, a
      # separate idea and the tool's test case, and `queenslink`, not the Alliance's, stay out)
      combined = {
        name = "through-running";
        crayons = lib.attrNames (
          lib.filterAttrs (name: _: !lib.elem name [ "jackson-heights" "queenslink" ]) crayons
        );
        view = "11.2/40.71/-74.0";
      };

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
              geojson = pkgs.runCommand "${name}-${c.output}" { } ''
                mkdir -p crayons/${name}
                cp ${dir}/fit.json ${dir}/osm_rail.json crayons/${name}/
                ${crayon}/bin/crayon ${name} export
                cp crayons/${name}/${c.output} $out
              '';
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
              printf 'https://openrailwaymap.app/#view=${view}&overlay-base64=%s' "$packed" > $out
            '';
          perCrayonPackages = lib.concatMapAttrs perCrayon crayons;
          # the combined overlay: the crayons' overlays merged per tile layer, their `added`
          # features concatenated and their `removed` ones joined (without repeats, by `id`);
          # either collection left out when empty
          combinedGeojson =
            pkgs.runCommand "${combined.name}.geojson" { nativeBuildInputs = [ pkgs.jq ]; }
              ''
                jq -s 'def collection($k; $fs): if $fs == [] then {} else {($k): {type: "FeatureCollection", features: $fs}} end; reduce (.[] | to_entries[]) as $l ({}; .[$l.key].added += ($l.value.added.features // []) | .[$l.key].removed += ($l.value.removed.features // [])) | map_values(collection("added"; .added) + collection("removed"; .removed | unique_by(.id)))' \
                  ${lib.concatMapStringsSep " " (name: "${perCrayonPackages.${name}}") combined.crayons} > $out
              '';
        in
        {
          inherit crayon;
          ${combined.name} = combinedGeojson;
          "${combined.name}-link" = link pkgs combined.name combined.view combinedGeojson;
        }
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
