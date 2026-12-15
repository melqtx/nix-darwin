{ config, ... }:

let
  inherit (config) theme;
  p = theme.palette;
in
{
  flake.homeModules.tooling =
    { lib, pkgs, ... }:
    let
      inherit (lib.meta) getExe;
      inherit (lib.lists) singleton;
    in
    {
      home.packages = singleton pkgs.typos;

      home.file.".hushlogin".text = "";

      # Preserve OrbStack's generated host definition while making the rest
      # of the SSH client configuration declarative.
      home.file.".ssh/config".force = true;

      xdg.configFile."mpv/mpv.conf".text = ''
        hwdec=videotoolbox
        vo=gpu-next
        profile=high-quality
        ytdl-format=bestvideo[height<=1440]+bestaudio/best
        save-position-on-quit=yes
        keep-open=yes
        osc=yes
        screenshot-directory=~/Pictures/screenshots
      '';

      xdg.configFile."uv/uv.toml".text = ''
        compile-bytecode = true
        python-preference = "managed"
      '';

      home.sessionVariables = {
        LESS = "--quit-if-one-screen --quit-on-intr --ignore-case --incsearch --LONG-PROMPT --no-edit-warn --chop-long-lines --HILITE-UNREAD --tilde --RAW-CONTROL-CHARS";
        MANPAGER = "sh -c 'col -bx | ${getExe pkgs.bat} --language man --plain --color always'";
        MANROFFOPT = "-c";
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        includes = singleton "~/.orbstack/ssh/config";

        settings."*" = {
          AddKeysToAgent = "no";
          Compression = false;
          ControlMaster = "auto";
          ControlPath = "~/.ssh/cm-%C";
          ControlPersist = "60m";
          ForwardAgent = false;
          ServerAliveCountMax = 3;
          ServerAliveInterval = 30;
          SetEnv.COLORTERM = "truecolor";
        };
      };

      # macOS supplies its own man implementation; there is no Home Manager
      # man package whose caches need generating.
      programs.man.generateCaches = false;

      programs = {
        bat = {
          enable = true;
          config = {
            theme = "ansi";
            style = "numbers,changes,header";
          };
        };
        bottom = {
          enable = true;
          settings = {
            flags.battery = true;
            processes = {
              default_grouped = true;
              default_memory_value = true;
            };
            styles = {
              cpu = {
                all_entry_color = p.foreground;
                avg_entry_color = p.accent;
                cpu_core_colors = [
                  p.accent
                  p.green
                  p.blue
                  p.magenta
                  p.cyan
                  p.yellow
                  p.red
                  p.white
                ];
              };
              memory = {
                ram_color = p.green;
                cache_color = p.yellow;
                swap_color = p.blue;
                arc_color = p.cyan;
                gpu_colors = [
                  p.accent
                  p.magenta
                  p.green
                  p.blue
                ];
              };
              network = {
                rx_color = p.green;
                tx_color = p.accent;
                rx_total_color = p.cyan;
                tx_total_color = p.yellow;
              };
              battery = {
                high_battery_color = p.green;
                medium_battery_color = p.yellow;
                low_battery_color = p.red;
              };
              tables.headers = {
                color = p.accent;
                bold = true;
              };
              graphs = {
                graph_color = p.muted;
                legend_text.color = p.white;
              };
              widgets = {
                border_color = p.border;
                selected_border_color = p.accent;
                widget_title.color = p.accent;
                text.color = p.foreground;
                selected_text = {
                  color = p.background;
                  bg_color = p.accent;
                };
                disabled_text.color = p.muted;
              };
            };
          };
        };
        broot = {
          enable = true;
          settings.modal = true;
        };
        eza = {
          enable = true;
          icons = "auto";
          git = true;
          enableFishIntegration = false;
          enableNushellIntegration = false;
        };
        yazi = {
          enable = true;
          shellWrapperName = "yy";
          settings.mgr = {
            show_hidden = true;
            sort_by = "natural";
            sort_dir_first = true;
            linemode = "size";
          };
          theme = {
            mgr = {
              cwd.fg = p.accent;
              find_keyword = {
                fg = p.yellow;
                bold = true;
                italic = true;
                underline = true;
              };
              find_position = {
                fg = p.magenta;
                bg = "reset";
                bold = true;
                italic = true;
              };
              symlink_target.italic = true;
              marker_copied = {
                fg = p.green;
                bg = p.green;
              };
              marker_cut = {
                fg = p.red;
                bg = p.red;
              };
              marker_marked = {
                fg = p.cyan;
                bg = p.cyan;
              };
              marker_selected = {
                fg = p.accent;
                bg = p.accent;
              };
              count_copied = {
                fg = p.background;
                bg = p.green;
              };
              count_cut = {
                fg = p.background;
                bg = p.red;
              };
              count_selected = {
                fg = p.background;
                bg = p.accent;
              };
              border_style.fg = p.border;
            };
            tabs = {
              active = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
              inactive = {
                fg = p.white;
                bg = p.modeline;
              };
            };
            mode = {
              normal_main = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
              normal_alt = {
                fg = p.accent;
                bg = p.modeline;
              };
              select_main = {
                fg = p.background;
                bg = p.blue;
                bold = true;
              };
              select_alt = {
                fg = p.blue;
                bg = p.modeline;
              };
              unset_main = {
                fg = p.background;
                bg = p.red;
                bold = true;
              };
              unset_alt = {
                fg = p.red;
                bg = p.modeline;
              };
            };
            indicator = {
              parent = {
                fg = p.foreground;
                bg = p.highlight;
              };
              current = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
              preview.underline = true;
            };
            status = {
              overall = {
                fg = p.white;
                bg = p.modeline;
              };
              perm_sep.fg = p.muted;
              perm_type.fg = p.green;
              perm_read.fg = p.yellow;
              perm_write.fg = p.red;
              perm_exec.fg = p.cyan;
              progress_label = {
                fg = p.foreground;
                bold = true;
              };
              progress_normal = {
                fg = p.green;
                bg = p.background;
              };
              progress_error = {
                fg = p.red;
                bg = p.background;
              };
            };
            which = {
              border.fg = p.border;
              mask.bg = p.highlight;
              cand.fg = p.accent;
              rest.fg = p.muted;
              desc.fg = p.foreground;
              separator_style.fg = p.muted;
            };
            confirm = {
              border.fg = p.accent;
              title = {
                fg = p.accent;
                bold = true;
              };
              body.fg = p.foreground;
              list.fg = p.white;
              btn_yes = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
              btn_no.fg = p.white;
            };
            spot = {
              border.fg = p.border;
              title = {
                fg = p.accent;
                bold = true;
              };
              tbl_col.fg = p.blue;
              tbl_cell = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
            };
            notify = {
              title_info.fg = p.green;
              title_warn.fg = p.yellow;
              title_error.fg = p.red;
            };
            pick = {
              border.fg = p.border;
              active = {
                fg = p.accent;
                bold = true;
              };
              inactive.fg = p.white;
            };
            input = {
              border.fg = p.accent;
              title.fg = p.accent;
              value.fg = p.foreground;
              selected.bg = p.selection;
            };
            cmp = {
              border.fg = p.border;
              active = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
              inactive.fg = p.white;
            };
            tasks = {
              border.fg = p.border;
              title.fg = p.accent;
              hovered = {
                fg = p.accent;
                bold = true;
              };
            };
            help = {
              border.fg = p.border;
              chord.fg = p.accent;
              action.fg = p.foreground;
              hovered = {
                fg = p.background;
                bg = p.accent;
                bold = true;
              };
            };
          };
        };
        carapace = {
          enable = true;
          # Sourced from a pre-generated static script in fish.mod.nix for faster startup.
          enableFishIntegration = false;
        };
        direnv = {
          enable = true;
          # Sourced from a pre-generated static script in fish.mod.nix for faster startup.
          enableFishIntegration = false;
          nix-direnv.enable = true;
        };
        fzf = {
          enable = true;
          defaultCommand = "${getExe pkgs.fd} --type f --hidden --exclude .git --exclude .jj";
          fileWidget.command = "${getExe pkgs.fd} --type f --hidden --exclude .git --exclude .jj";
          changeDirWidget.command = "${getExe pkgs.fd} --type d --hidden --exclude .git --exclude .jj";
          defaultOptions = [
            "--height=40%"
            "--layout=reverse"
            "--border=rounded"
          ];
          colors = {
            bg = p.background;
            "bg+" = p.highlight;
            fg = p.white;
            "fg+" = p.foreground;
            hl = p.accent;
            "hl+" = p.accent;
            header = p.muted;
            info = p.yellow;
            pointer = p.accent;
            marker = p.green;
            prompt = p.accent;
            spinner = p.blue;
            inherit (p) border;
          };
          # Atuin owns Ctrl+R; retain fzf's file/directory bindings.
          historyWidget.fish.command = "";
          historyWidget.nushell.command = "";
        };
        ripgrep = {
          enable = true;
          arguments = [
            "--line-number"
            "--smart-case"
          ];
        };
        zoxide = {
          enable = true;
          # Sourced from a pre-generated static script in fish.mod.nix for faster startup.
          enableFishIntegration = false;
        };
      };
    };
}
