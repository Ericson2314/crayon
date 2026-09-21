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

      # export + smoke test, from the committed alignment
      checks = forAll (pkgs: {
        ties =
          pkgs.runCommand "lirr-crayon-ties"
            {
              nativeBuildInputs = [ pkgs.python3 ];
              src = self;
            }
            ''
              cp -r $src/. .
              chmod -R u+w .
              python3 export.py
              python3 test.py
              cp lirr_reroute.geojson $out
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
