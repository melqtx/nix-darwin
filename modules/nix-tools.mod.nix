{ ... }:

{
  flake.darwinModules.nix-tools =
    { lib, pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.nh
        pkgs.nvd
        pkgs.nix-output-monitor
        pkgs.statix
        pkgs.deadnix
        pkgs.comma
      ];

      # Show exact package and closure deltas before switching /run/current-system.
      system.activationScripts.preActivation.text = lib.modules.mkAfter /* bash */ ''
        if [ -e /run/current-system ] && [ -n "''${systemConfig:-}" ]; then
          ${lib.meta.getExe pkgs.nvd} --nix-bin-dir=/nix/var/nix/profiles/default/bin diff /run/current-system "$systemConfig" || true
        fi
      '';
    };
}
