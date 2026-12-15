{ inputs, ... }:

{
  flake.darwinModules.homebrew =
    { config, lib, ... }:
    let
      inherit (lib.lists) singleton;
    in
    {
      imports = singleton inputs.nix-homebrew.darwinModules.nix-homebrew;

      nix-homebrew = {
        enable = true;
        # Avoid spawning `brew shellenv` on every Fish shell startup; static
        # HOMEBREW_* variables and completion paths are declared in fish.mod.nix.
        enableFishIntegration = false;
        user = config.system.primaryUser;
        autoMigrate = true;
        mutableTaps = false;
        # Pin the Homebrew engine alongside its declarative taps.
        package = inputs.homebrew-brew // {
          name = "brew-7.0.21";
          version = "7.0.21";
        };
        taps = {
          "homebrew/homebrew-core" = inputs.homebrew-core;
          "homebrew/homebrew-cask" = inputs.homebrew-cask;
          "anomalyco/homebrew-tap" = inputs.homebrew-anomalyco;
        };
      };

      system.activationScripts.setup-homebrew.text = lib.mkBefore (
        lib.optionalString (config.nix-homebrew.autoMigrate && !config.nix-homebrew.mutableTaps) (
          lib.concatMapStringsSep "\n" (
            prefix:
            let
              taps = lib.escapeShellArg "${prefix.library}/Taps";
              backup = lib.escapeShellArg "${prefix.library}/Taps.before-nix.XXXXXX";
            in
            ''
              if [ -d ${taps} ] && [ ! -L ${taps} ]; then
                taps_backup=$(/usr/bin/mktemp -d ${backup})
                /bin/mv ${taps} "$taps_backup/Taps"
                /bin/chmod 755 "$taps_backup"
                echo "Saved existing Homebrew taps to $taps_backup/Taps" >&2
              fi
            ''
          ) (lib.filter (prefix: prefix.enable) (lib.attrValues config.nix-homebrew.prefixes))
        )
      );

      homebrew = {
        enable = true;
        # Avoid spawning `brew shellenv` on every Fish shell startup; static
        # HOMEBREW_* variables and completion paths are declared in fish.mod.nix.
        enableFishIntegration = false;
        taps = lib.attrsets.attrNames config.nix-homebrew.taps;

        onActivation = {
          # Keep rebuilds fast and non-destructive. Update/upgrade explicitly
          # with Homebrew when desired instead of doing it during activation.
          autoUpdate = false;
          upgrade = false;
          cleanup = "none";
        };

        brews = [
          "mas"
          "ffmpeg"
          "imagemagick"
          "vnstat"
          "wrangler"
          "mole"
          "anomalyco/tap/opencode"
        ];

        casks = [
          "anki"
          "chatgpt"
          "claude"
          "cloudflare-warp"
          "discord"
          "google-chrome"
          "kitty"
          "mac-mouse-fix"
          "notion-calendar"
          "obsidian"
          "orbstack"
          "prismlauncher"
          "raycast"
          "rectangle"
          "selfcontrol"
          "shottr"
          "signal"
          "spotify"
          "t3-code"
          "visual-studio-code"
          "vlc"
          "vorssaint"
          "zulip"
        ];

        # MAS 7 requires interactive root and, for newly acquired apps, Apple
        # Account authentication. nix-darwin runs this Brew bundle as the
        # primary user, so homebrew.masApps would make every rebuild fail.
        # `install-mas-apps` in the Fish module performs this interactive step.
      };
    };
}
