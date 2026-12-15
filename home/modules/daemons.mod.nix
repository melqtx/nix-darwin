{ ... }:

{
  flake.homeModules.daemons =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.meta) getExe getExe';
      homeDir = config.home.homeDirectory;
      fiberviewDir = "${homeDir}/Documents/code/FiberView/outputs/FiberView";
    in
    {
      launchd.agents = {
        whoburnedmore-sync = {
          enable = true;
          config = {
            ProgramArguments = [
              (getExe' pkgs.nodejs_24 "npm")
              "exec"
              "--yes"
              "--ignore-scripts"
              "--package"
              "whoburnedmore@0.9.21"
              "--"
              "whoburnedmore"
              "sync"
            ];
            EnvironmentVariables.PATH = lib.concatStringsSep ":" [
              "${pkgs.nodejs_24}/bin"
              "/opt/homebrew/bin"
              "/usr/local/bin"
              "/usr/bin"
              "/bin"
              "/usr/sbin"
              "/sbin"
            ];
            StartInterval = 900;
            RunAtLoad = true;
            # Keep ProcessType Standard so macOS does not I/O-throttle transcript scans.
            ProcessType = "Standard";
            Nice = 0;
            StandardOutPath = "${config.xdg.configHome}/whoburnedmore/sync.log";
            StandardErrorPath = "${config.xdg.configHome}/whoburnedmore/sync.log";
          };
        };

        fiberview-monitor = {
          enable = true;
          config = {
            ProgramArguments = [
              (getExe pkgs.python3)
              "${fiberviewDir}/monitor.py"
            ];
            WorkingDirectory = fiberviewDir;
            StandardErrorPath = "${fiberviewDir}/monitor.err.log";
            ProcessType = "Background";
            LowPriorityIO = true;
            RunAtLoad = true;
            KeepAlive = true;
            ThrottleInterval = 5;
          };
        };
      };
    };
}
