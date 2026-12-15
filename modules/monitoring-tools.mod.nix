{ ... }:

{
  flake.darwinModules.monitoring-tools =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.dua
        pkgs.dust
        pkgs.procs
        pkgs.bandwhich
        pkgs.nmap
        pkgs.mtr
        pkgs.fastfetch
      ];
    };
}
