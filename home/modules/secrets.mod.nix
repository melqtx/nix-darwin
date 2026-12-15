{ inputs, ... }:

{
  flake.homeModules.secrets =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;
    in
    {
      imports = singleton inputs.sops-nix.homeManagerModules.sops;

      home.packages = [
        pkgs.age
        pkgs.sops
      ];

      # Uses the existing age identity on disk; encrypted files in secrets/
      # (matching .sops.yaml) can be declared under sops.secrets.* and decrypted
      # at Home Manager activation time.
      sops = {
        age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        validateSopsFiles = false;
      };
    };
}
