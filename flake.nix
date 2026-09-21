{
  description = "LIRR reroute sketch through Jackson Heights: alignment, fit, GeoJSON overlay";

  # TODO: pinned (2026-09-21) to a nixpkgs revision whose lean4 is in the binary cache,
  # because nixos-unstable at the time had been evaluated before lean4 built. Once
  #   nix path-info --store https://cache.nixos.org github:NixOS/nixpkgs/nixos-unstable#lean4
  # succeeds, change this back to "github:NixOS/nixpkgs/nixos-unstable" and run
  # `nix flake update`.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/35e212742ceab4ae1dcfbfd9039a39215c816e8e";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      # the source without outputs and scratch, so those do not rebuild everything
      src = nixpkgs.lib.fileset.toSource {
        root = ./.;
        fileset = nixpkgs.lib.fileset.unions [
          ./lakefile.toml
          ./lake-manifest.json
          ./lean-toolchain
          ./Crayon
          ./Fit.lean
          ./Export.lean
          ./Test.lean
          ./fit.json
          ./osm_rail.json
          ./osm_roads.json
        ];
      };
    in
    {
      packages = forAll (
        pkgs:
        let
          # the three programs: `fit`, `export`, `test`
          crayon = pkgs.stdenv.mkDerivation {
            name = "crayon";
            inherit src;
            nativeBuildInputs = [ pkgs.lean4 ];
            buildPhase = ''
              export HOME=$TMPDIR
              lake build
            '';
            installPhase = ''
              mkdir -p $out/bin
              cp .lake/build/bin/fit .lake/build/bin/export .lake/build/bin/test $out/bin/
            '';
          };
          # the GeoJSON, rendered from the committed design and fit
          geojson = pkgs.runCommand "lirr_reroute.geojson" { inherit src; } ''
            cp $src/fit.json $src/osm_rail.json .
            ${crayon}/bin/export
            cp lirr_reroute.geojson $out
          '';
          # the link: openrailwaymap.app with the gzipped GeoJSON in its URL (nothing is hosted;
          # the GeoJSON can also be pasted into the map's overlay field). For another instance,
          # replace the host.
          link = pkgs.runCommand "lirr_reroute.link" { nativeBuildInputs = [ pkgs.jq ]; } ''
            packed=$(gzip -c -n ${geojson} | base64 -w0 | jq -sRr @uri)
            printf 'https://openrailwaymap.app/#view=13/40.745/-73.9&overlay-base64=%s' "$packed" > $out
          '';
        in
        {
          inherit crayon geojson link;
          default = geojson;
        }
      );

      # the smoke test: every tie holds in the rendered GeoJSON
      checks = forAll (
        pkgs:
        let
          p = self.packages.${pkgs.system};
        in
        {
          ties = pkgs.runCommand "lirr-crayon-ties" { inherit src; } ''
            cp $src/fit.json $src/osm_rail.json .
            cp ${p.geojson} lirr_reroute.geojson
            ${p.crayon}/bin/test
            touch $out
          '';
        }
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
            command = pkgs.lib.getExe pkgs.nixfmt;
            includes = [ "*.nix" ];
          };
        }
      );
    };
}
