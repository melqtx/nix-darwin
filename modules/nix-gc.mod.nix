{ ... }:

{
  flake.darwinModules.nix-gc = {
    launchd.daemons.nix-gc = {
      script = ''
        set -euo pipefail
        /nix/var/nix/profiles/default/bin/nix-env --delete-generations +5 --profile /nix/var/nix/profiles/system
        /nix/var/nix/profiles/default/bin/nix-collect-garbage
      '';
      serviceConfig = {
        StartCalendarInterval = [
          {
            Weekday = 0;
            Hour = 4;
            Minute = 0;
          }
        ];
        LowPriorityIO = true;
        ProcessType = "Background";
      };
    };
  };
}
