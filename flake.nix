{
  description = "LIRR reroute sketch through Jackson Heights: alignment, fit, GeoJSON overlay";

  # nixos-unstable, but pinned for now to a revision whose lean4 is in the binary cache
  # (the channel's current revision was evaluated before lean4 built); drop the rev when
  # the channel has caught up.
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
    in
    {
      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.python3
            pkgs.lean4
          ];
        };
      });

      # the GeoJSON, rendered from the committed design and fit
      packages = forAll (pkgs: {
        default =
          pkgs.runCommand "lirr_reroute.geojson"
            {
              nativeBuildInputs = [ pkgs.python3 ];
              src = self;
            }
            ''
              cp -r $src/. .
              chmod -R u+w .
              python3 export.py
              cp lirr_reroute.geojson $out
            '';
      });

      # the smoke test: every tie holds in the rendered GeoJSON
      checks = forAll (pkgs: {
        ties =
          pkgs.runCommand "lirr-crayon-ties"
            {
              nativeBuildInputs = [ pkgs.python3 ];
              src = self;
              geojson = self.packages.${pkgs.system}.default;
            }
            ''
              cp -r $src/. .
              chmod -R u+w .
              cp $geojson lirr_reroute.geojson
              python3 test.py
              touch $out
            '';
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
