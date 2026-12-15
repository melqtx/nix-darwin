{ config, ... }:

let
  inherit (config) theme;
in
{
  flake.homeModules.starship =
    { lib, pkgs, ... }:
    let
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe;
      jjStarship = getExe pkgs.jj-starship;
    in
    {
      home.packages = singleton pkgs.jj-starship;

      programs.starship = {
        enable = true;
        # Sourced from a pre-generated static script in fish.mod.nix for faster startup.
        enableFishIntegration = false;

        settings = {
          format = "$directory\${custom.jj}$nix_shell$python$line_break$character";

          character = {
            success_symbol = "[（✿ ◕ ᴗ◕\\)つ━━✫・*。](dimmed)";
            error_symbol = "[ Ψ\\(`_´ # \\)↝ ](red)";
            vimcmd_symbol = "[󰄛 ❮](${theme.palette.terminalMuted})";
          };

          custom.jj = {
            when = "${jjStarship} detect";
            command = jjStarship;
            format = "$output";
          };

          directory = {
            format = "[$path]($style)[$read_only]($read_only_style) ";
            style = "bold green";
          };

          python = {
            format = "( [\\($virtualenv\\)]($style))";
            style = "bright-black";
          };

          nix_shell = {
            format = " [$symbol$state( \\($name\\))]($style)";
            symbol = " ";
            style = "dimmed purple";
          };
        };
      };
    };
}
