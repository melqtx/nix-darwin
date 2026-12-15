{ inputs, ... }:

{
  flake.homeModules.nushell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.meta) getExe;
      bottom = getExe pkgs.bottom;
      neovim = getExe inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.nvim;
    in
    {
      programs.nushell = {
        enable = true;
        loadSessionVariables = false;
        configDir = "${config.home.homeDirectory}/Library/Application Support/nushell";
        settings = {
          show_banner = false;
          buffer_editor = config.home.sessionVariables.EDITOR;
        };
        environmentVariables = {
          inherit (config.home.sessionVariables)
            EDITOR
            LESS
            MANPAGER
            MANROFFOPT
            NH_FLAKE
            RUST_SRC_PATH
            VISUAL
            ;
        };
        extraConfig = ''
          $env.PATH = (${
            lib.hm.nushell.toNushell { } [
              "${config.home.profileDirectory}/bin"
              "/run/current-system/sw/bin"
              "${config.home.homeDirectory}/.cargo/bin"
              "${config.home.homeDirectory}/go/bin"
              "${config.home.homeDirectory}/.local/bin"
              "/opt/homebrew/bin"
              "/opt/homebrew/sbin"
            ]
          } | append $env.PATH | uniq)
        '';
        shellAliases = {
          btm = bottom;
          dots = "cd ${config.home.sessionVariables.NH_FLAKE}";
          nv = neovim;
          top = bottom;
          v = getExe pkgs.helix;
        };
      };
    };
}
