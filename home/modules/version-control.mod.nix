{ config, ... }:

let
  inherit (config) profile theme;
  p = theme.palette;
in
{
  flake.homeModules.version-control =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib.lists) singleton;
      inherit (lib.meta) getExe;
      jj = getExe pkgs.jujutsu;
      shellAliases = {
        j = getExe config.programs.jjui.package;
        js = "${jj} status";
        jd = "${jj} diff";
        jl = "${jj} log";
        jn = "${jj} new";
        jc = "${jj} commit";
        jcp = "${jj} checkpoint";
        jb = "${jj} bookmark list";
        jf = "${jj} git fetch";
        jop = "${jj} ops";
        jsh = "${jj} show";
        ju = "${jj} undo";
      };

      user = {
        inherit (profile) name email;
      };

      allowedSigners = pkgs.writeText "ssh-allowed-signers" ''
        ${profile.email} namespaces="git" ${profile.sshSigningPublicKey}
      '';

      gitSettings = {
        user = user // {
          signingkey = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
        };

        init.defaultBranch = "main";
        core.editor = config.home.sessionVariables.EDITOR;
        commit.gpgsign = true;
        tag.gpgsign = true;
        gpg = {
          format = "ssh";
          ssh.allowedSignersFile = toString allowedSigners;
        };

        fetch = {
          prune = true;
          fsckObjects = true;
        };

        pull.rebase = false;
        receive.fsckObjects = true;
        transfer.fsckObjects = true;
        credential.helper = "osxkeychain";
      };

      jjSettings = {
        inherit user;

        aliases = {
          ".." = [
            "edit"
            "@-"
          ];
          ",," = [
            "edit"
            "@+"
          ];
          a = [
            "file"
            "track"
          ];
          c = singleton "commit";
          d = singleton "diff";
          e = singleton "edit";
          f = [
            "git"
            "fetch"
          ];
          l = singleton "log";
          la = [
            "log"
            "--revisions"
            "::"
          ];
          n = singleton "new";
          p = [
            "git"
            "push"
          ];
          resolve-ast = [
            "resolve"
            "--tool"
            "mergiraf"
          ];
          s = singleton "status";
          sh = singleton "show";
          sq = singleton "squash";
          sqi = [
            "squash"
            "--interactive"
          ];
          u = singleton "undo";
          checkpoint = singleton "commit";
          review = [
            "diff"
            "--stat"
          ];
          stack = [
            "log"
            "--revisions"
            "trunk()..@ | trunk()"
          ];
          ops = [
            "op"
            "log"
            "--limit"
            "12"
          ];
          rebase-trunk = [
            "rebase"
            "--destination"
            "trunk()"
          ];
          push-preview = [
            "git"
            "push"
            "--dry-run"
          ];
        };

        git.colocate = true;

        merge-tools.mergiraf.program = getExe pkgs.mergiraf;

        revsets.log = /* jj-revset */ ''
          present(@) | present(trunk()) | ancestors(remote_bookmarks().. | @.., 8)
        '';

        ui = {
          default-command = "status";
          editor = config.home.sessionVariables.EDITOR;
          conflict-marker-style = "snapshot";
          diff-editor = ":builtin";
          graph.style = "curved";
        };

        fsmonitor = {
          backend = "watchman";
          watchman.register-snapshot-trigger = true;
        };

        templates = {
          draft_commit_description = /* jj-template */ ''
            concat(
              coalesce(description, "\n"),
              surround(
                "\nJJ: This commit contains the following changes:\n", "",
                indent("JJ:     ", diff.stat(72)),
              ),
              "\nJJ: ignore-rest\n",
              diff.git(),
            )
          '';

          git_push_bookmark = ''"mel/change-" ++ change_id.short()'';
        };

        remotes."*" = {
          auto-track-bookmarks = "mel/*";
          push-new-bookmarks = true;
        };

        signing = {
          behavior = "own";
          backend = "ssh";
          key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
          backends.ssh.allowed-signers = toString allowedSigners;
        };
      };

    in
    {
      home.packages = [
        pkgs.lazygit
        pkgs.mergiraf
        pkgs.watchman
      ];

      xdg.configFile."git/config".enable = false;
      home.file.".gitconfig" = {
        force = true;
        source = config.xdg.configFile."git/config".source;
      };

      programs.git = {
        enable = true;
        settings = gitSettings;
      };
      xdg.configFile."gh/config.yml".force = true;

      programs.gh = {
        enable = true;
        settings = {
          git_protocol = "ssh";
          color_labels = "enabled";
          aliases = {
            co = "pr checkout";
          };
        };
      };
      programs.jjui = {
        enable = true;
        settings.ui.colors = {
          ":selected".bg = p.highlight;
          dimmed = p.muted;
          title = {
            fg = p.accent;
            bold = true;
          };
          shortcut = p.accent;
          matched = p.yellow;
          target_marker = {
            fg = p.background;
            bg = p.red;
            bold = true;
          };
          source_marker = {
            fg = p.background;
            bg = p.cyan;
          };
          success = p.green;
          error = p.red;
          "flash:selected" = p.accent;
          "confirmation text" = {
            fg = p.accent;
            bold = true;
          };
          "confirmation:selected" = {
            fg = p.background;
            bg = p.accent;
            bold = true;
          };
          "confirmation dimmed" = p.white;
          "help title" = {
            fg = p.accent;
            bold = true;
          };
          "revisions details:selected" = {
            bg = p.highlight;
            bold = true;
          };
          "revisions details dimmed:selected".fg = p.accent;
          "revset title" = p.accent;
          "revset text" = {
            fg = p.green;
            bold = true;
          };
          "revset completion".bg = p.modeline;
          "revset completion dimmed".fg = p.muted;
          "revset completion text".fg = p.foreground;
          "revset completion matched" = {
            fg = p.accent;
            underline = true;
            bold = true;
          };
          "revset completion:selected" = {
            bg = p.highlight;
            bold = true;
          };
          "revset completion dimmed:selected".fg = p.yellow;
          "revset completion text:selected".fg = p.accent;
          "status title" = {
            fg = p.background;
            bg = p.accent;
            bold = true;
          };
          "git title" = {
            fg = p.background;
            bg = p.accent;
            bold = true;
          };
          "git matched" = {
            fg = p.accent;
            bold = true;
          };
          "git remote title" = {
            fg = p.accent;
            bg = "default";
            bold = true;
          };
          "git:selected" = {
            fg = p.accent;
            bg = "default";
            bold = true;
            underline = false;
          };
          "bookmarks title" = {
            fg = p.background;
            bg = p.accent;
            bold = true;
          };
          "bookmarks matched" = {
            fg = p.accent;
            bold = true;
          };
          "bookmarks remote title" = {
            fg = p.accent;
            bg = "default";
            bold = true;
          };
          "bookmarks:selected" = {
            fg = p.accent;
            bg = "default";
            bold = true;
            underline = false;
          };
          "picker dimmed".fg = p.muted;
          "picker:selected" = {
            fg = p.accent;
            bg = p.highlight;
            bold = true;
            underline = false;
          };
          "annotation header" = {
            fg = p.accent;
            bold = true;
          };
          "annotation dimmed" = p.muted;
          "annotation error" = p.red;
          "annotation:selected".bg = p.highlight;
          "syntax keyword" = {
            fg = p.blue;
            bold = true;
          };
          "syntax string" = p.green;
          "syntax number" = p.yellow;
          "syntax comment" = {
            fg = p.muted;
            italic = true;
          };
          "syntax function" = p.accent;
          "syntax type" = p.yellow;
        };
      };
      programs.jujutsu = {
        enable = true;
        ediff = false;
        settings = jjSettings;
      };
      programs.fish.shellAliases = shellAliases;
      programs.nushell.shellAliases = shellAliases;
      programs.delta = {
        enable = true;
        enableGitIntegration = true;
        enableJujutsuIntegration = true;
        options = {
          dark = true;
          navigate = true;
          line-numbers = true;
        };
      };
    };
}
