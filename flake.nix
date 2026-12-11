{
  description = "ZMK firmware for the Sofle";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    zmk-nix.url = "github:lilyinstarlight/zmk-nix";
    zmk-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{ self, ... }:
    let
      inherit (inputs) flake-parts treefmt-nix zmk-nix;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      # zmk-nix only builds on these.
      systems = builtins.attrNames zmk-nix.packages;

      imports = [ treefmt-nix.flakeModule ];

      perSystem =
        {
          config,
          pkgs,
          inputs',
          ...
        }:
        let
          python3 = pkgs.python3.override {
            self = python3;
            packageOverrides = _: prev: {
              canopen = prev.canopen.overridePythonAttrs {
                # Timing-sensitive tests, flaky on macOS: Hydra fails them too,
                # so canopen is never cached for Darwin.
                doCheck = !pkgs.stdenv.hostPlatform.isDarwin;
              };
            };
          };
        in
        {
          treefmt = import ./treefmt.nix;

          # treefmt only applies statix fixes; this also fails on the warnings
          # statix cannot fix.
          checks.statix = pkgs.runCommandLocal "statix-check" { } ''
            ${pkgs.lib.getExe config.treefmt.programs.statix.package} check ${./.}
            touch $out
          '';

          packages = {
            default = config.packages.firmware;

            firmware = inputs'.zmk-nix.legacyPackages.buildSplitKeyboard {
              name = "firmware";

              src = pkgs.lib.sourceFilesBySuffices self [
                ".board"
                ".cmake"
                ".conf"
                ".defconfig"
                ".dts"
                ".dtsi"
                ".json"
                ".keymap"
                ".overlay"
                ".shield"
                ".yml"
                "_defconfig"
              ];

              board = "nice_nano_v2";
              shield = "sofle_%PART%";
              enableZmkStudio = true;

              # setuptools >= 81 no longer ships pkg_resources, but the nanopb
              # generator bundled with Zephyr still imports it.
              postConfigure = ''
                cat > ../modules/lib/nanopb/generator/pkg_resources.py <<'EOF'
                def resource_filename(package, resource):
                    from importlib import resources
                    return str(resources.files(package) / resource)
                EOF
              '';

              zephyrDepsHash = "sha256-F03oJNHWmHlpFc1JHyvqX02WL+Pg6ZcNWpCaiDfJANA=";

              meta = {
                description = "ZMK firmware";
                license = pkgs.lib.licenses.mit;
                platforms = pkgs.lib.platforms.all;
              };
            };

            flash = inputs'.zmk-nix.packages.flash.override { inherit (config.packages) firmware; };
            inherit (inputs'.zmk-nix.packages) update;
          };

          devShells.default = pkgs.callPackage "${zmk-nix}/nix/shell.nix" {
            inherit python3;
            extraPackages = [
              pkgs.nixd
              pkgs.nixfmt
              config.treefmt.build.wrapper
            ];
          };
        };
    };
}
