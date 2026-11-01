{ inputs, ... }:

{
  flake.homeModules.nix =
    { pkgs, ... }:
    let
      checkDots = pkgs.writeShellApplication {
        name = "check-dots";
        text = ''
          flake="''${NH_FLAKE:-$HOME/dots}"
          nix flake check --no-build --no-write-lock-file "$flake"
          nix build --no-link --no-write-lock-file \
            "$flake#checks.aarch64-darwin.lint" \
            "$flake#checks.aarch64-darwin.lua" \
            "$flake#checks.aarch64-darwin.python" \
            "$flake#checks.aarch64-darwin.json"
        '';
      };
    in
    {
      home.packages = [
        (pkgs.writeShellApplication {
          name = "rebuild";
          runtimeInputs = [ pkgs.nh ];
          text = ''
            exec nh darwin switch "''${NH_FLAKE:-$HOME/dots}" "$@"
          '';
        })
        checkDots
        (pkgs.writeShellApplication {
          name = "clean-nix";
          runtimeInputs = [ pkgs.nh ];
          text = ''
            exec nh clean all --keep 5 --keep-since 7d "$@"
          '';
        })
        (pkgs.writeShellApplication {
          name = "update-dots";
          runtimeInputs = [
            pkgs.nh
            checkDots
          ];
          text = ''
            flake="''${NH_FLAKE:-$HOME/dots}"
            nix flake update --flake "$flake"
            check-dots
            nh darwin switch "$flake" "$@"
            if command -v brew >/dev/null 2>&1; then
              printf '\nOutdated Homebrew packages:\n'
              brew outdated --greedy
              printf "\nRun 'brew upgrade --greedy' to upgrade outdated Homebrew packages.\n"
            fi
          '';
        })
      ];
      nix.registry.nixpkgs.flake = inputs.nixpkgs;
      nix.nixPath = [ "nixpkgs=flake:nixpkgs" ];

      home.extraDependencies = [
        inputs.nixpkgs.outPath
      ];
    };
}
