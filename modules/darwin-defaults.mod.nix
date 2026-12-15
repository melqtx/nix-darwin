{ ... }:

{
  flake.darwinModules.darwin-defaults =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.meta) getExe;
      inherit (lib.modules) mkAfter;
      inherit (lib.strings) escapeShellArg;

      primaryUser = config.system.primaryUser;
      userHome = config.users.users.${primaryUser}.home;

      mergeHotkeys = pkgs.writeText "merge-symbolic-hotkeys.py" /* python */ ''
        import os
        import plistlib
        import sys

        path = sys.argv[1]
        if os.path.exists(path) and os.path.getsize(path) > 0:
            with open(path, "rb") as f:
                data = plistlib.load(f)
        else:
            data = {}

        hotkeys = data.setdefault("AppleSymbolicHotKeys", {})
        desired = {
            "64": {
                "enabled": False,
                "value": {"parameters": [32, 49, 1048576], "type": "standard"},
            },
            "65": {
                "enabled": False,
                "value": {"parameters": [32, 49, 1572864], "type": "standard"},
            },
            "118": {
                "enabled": True,
                "value": {"parameters": [65535, 18, 262144], "type": "standard"},
            },
            "119": {
                "enabled": True,
                "value": {"parameters": [65535, 19, 262144], "type": "standard"},
            },
            "120": {
                "enabled": True,
                "value": {"parameters": [65535, 20, 262144], "type": "standard"},
            },
            "121": {
                "enabled": True,
                "value": {"parameters": [65535, 21, 262144], "type": "standard"},
            },
            "122": {
                "enabled": True,
                "value": {"parameters": [65535, 23, 262144], "type": "standard"},
            },
        }

        changed = False
        for key, value in desired.items():
            if hotkeys.get(key) != value:
                hotkeys[key] = value
                changed = True

        if not changed:
            sys.exit(0)

        with open(path, "wb") as f:
            plistlib.dump(data, f, fmt=plistlib.FMT_XML)
        sys.exit(10)
      '';
    in
    {
      networking.applicationFirewall = {
        enable = true;
        enableStealthMode = true;
        allowSigned = true;
        allowSignedApp = true;
      };

      security.pam.services.sudo_local = {
        touchIdAuth = true;
        reattach = true;
      };

      security.sudo.extraConfig = /* sudoers */ ''
        Defaults lecture = never
        Defaults pwfeedback
      '';

      system.defaults = {
        dock = {
          autohide = true;
          autohide-delay = 0.05;
          autohide-time-modifier = 0.25;
          expose-animation-duration = 0.0;
          launchanim = false;
          # Stable Space ordering; macOS must not reshuffle workspaces by
          # recent use.
          mru-spaces = false;
          show-recents = false;
          showhidden = true;

          # HOT CORNERS OFF (1 = no action)
          wvous-bl-corner = 1;
          wvous-br-corner = 1;
          wvous-tl-corner = 1;
          wvous-tr-corner = 1;
        };

        finder = {
          AppleShowAllExtensions = true;
          AppleShowAllFiles = true;
          FXDefaultSearchScope = "SCcf";
          FXEnableExtensionChangeWarning = false;
          FXPreferredViewStyle = "Nlsv";
          FXRemoveOldTrashItems = true;
          NewWindowTarget = "Home";
          QuitMenuItem = true;
          ShowPathbar = true;
          ShowStatusBar = true;
          _FXShowPosixPathInTitle = true;
          _FXSortFoldersFirst = true;
        };

        NSGlobalDomain = {
          AppleICUForce24HourTime = true;
          AppleKeyboardUIMode = 3;
          AppleMeasurementUnits = "Centimeters";
          AppleMetricUnits = 1;
          ApplePressAndHoldEnabled = false;
          AppleScrollerPagingBehavior = true;
          # Cmd+Tab must follow the app to its Space; with this false the app
          # activates (menu bar changes) but the workspace never switches.
          AppleSpacesSwitchOnActivate = true;
          AppleTemperatureUnit = "Celsius";
          InitialKeyRepeat = 15;
          KeyRepeat = 2;
          NSAutomaticCapitalizationEnabled = false;
          NSAutomaticDashSubstitutionEnabled = false;
          NSAutomaticInlinePredictionEnabled = false;
          NSAutomaticPeriodSubstitutionEnabled = false;
          NSAutomaticQuoteSubstitutionEnabled = false;
          NSDocumentSaveNewDocumentsToCloud = false;
          NSNavPanelExpandedStateForSaveMode = true;
          NSWindowResizeTime = 0.003;
          NSWindowShouldDragOnGesture = true;
          PMPrintingExpandedStateForPrint = true;
        };

        # These are all per-user preference domains; written system-wide they
        # lose to the values already present in the user domain.
        CustomUserPreferences = {
          "com.apple.AdLib" = {
            allowApplePersonalizedAdvertising = false;
            allowIdentifierForAdvertising = false;
            forceLimitAdTracking = true;
            personalizedAdsMigrated = false;
          };

          "com.apple.desktopservices" = {
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };

          "com.apple.finder" = {
            DisableAllAnimations = true;
            WarnOnEmptyTrash = false;
          };

        };

        screensaver = {
          askForPassword = true;
          askForPasswordDelay = 0;
        };

        controlcenter.BatteryShowPercentage = true;

        loginwindow = {
          DisableConsoleAccess = true;
          GuestEnabled = false;
        };

        menuExtraClock = {
          Show24Hour = true;
          ShowSeconds = false;
        };

        screencapture = {
          disable-shadow = true;
          location = "${userHome}/Pictures/screenshots";
          type = "png";
        };

        SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;

        trackpad.Clicking = true;
      };

      # Create the screenshot target and merge only the symbolic shortcuts we
      # own. A system.defaults dictionary assignment replaces every unrelated
      # macOS shortcut, while defaults -dict-add preserves the existing map.
      system.activationScripts.postActivation.text = mkAfter /* bash */ ''
        /usr/bin/install -d -o ${primaryUser} -g staff ${escapeShellArg config.system.defaults.screencapture.location}
        /usr/bin/chflags nohidden ${escapeShellArg userHome}/Library

        primary_uid=$(/usr/bin/id -u ${escapeShellArg primaryUser})
        run_as_primary_user() {
          /bin/launchctl asuser "$primary_uid" /usr/bin/sudo --user ${escapeShellArg primaryUser} "$@"
        }

        # Raycast owns the launcher shortcut. Atomically merge only the symbolic
        # hotkeys we own (disable Spotlight 64/65, enable Spaces 1-5 on 118-122)
        # and reload Dock/settings only when the plist actually changed.
        hotkeys_plist=$(run_as_primary_user /usr/bin/mktemp /tmp/symbolichotkeys.XXXXXX.plist)
        trap '/bin/rm -f "$hotkeys_plist"' EXIT
        run_as_primary_user /usr/bin/defaults export com.apple.symbolichotkeys "$hotkeys_plist" 2>/dev/null || true

        merge_rc=0
        run_as_primary_user ${getExe pkgs.python3} ${mergeHotkeys} "$hotkeys_plist" || merge_rc=$?
        if [ "$merge_rc" -eq 10 ]; then
          run_as_primary_user /usr/bin/defaults import com.apple.symbolichotkeys "$hotkeys_plist"
          activate_settings=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
          if [ -x "$activate_settings" ]; then
            run_as_primary_user "$activate_settings" -u || echo "Shortcut reload failed; log out and back in to apply preferences." >&2
          fi
          run_as_primary_user /usr/bin/killall Dock 2>/dev/null || true
        elif [ "$merge_rc" -ne 0 ]; then
          exit "$merge_rc"
        fi
        /bin/rm -f "$hotkeys_plist"
        trap - EXIT
      '';
    };
}
