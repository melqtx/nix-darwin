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
      imports = [
        inputs.nix-index-database.homeModules.nix-index
      ];

      programs.nix-index = {
        enable = true;
        enableFishIntegration = true;
      };
      programs.nix-index-database.comma.enable = true;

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
            pkgs.gh
            checkDots
          ];
          text = ''
            flake="''${NH_FLAKE:-$HOME/dots}"
            token_args=()
            if token=$(gh auth token 2>/dev/null) && [ -n "$token" ]; then
              token_args=(--option access-tokens "github.com=$token")
            fi
            nix flake update "''${token_args[@]}" --flake "$flake"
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
