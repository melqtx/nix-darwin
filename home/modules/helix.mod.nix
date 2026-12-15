{ config, inputs, ... }:

let
  inherit (config) theme;
  p = theme.palette;
in
{
  flake.homeModules.helix =
    { lib, pkgs, ... }:
    let
      inherit (lib.meta) getExe;
      inherit (inputs.self.packages.${pkgs.stdenv.hostPlatform.system})
        helix-darwin-app
        hx-github-permalink
        ;
      language = name: formatter: servers: {
        inherit name formatter;
        auto-format = true;
        language-servers = servers;
      };
      prettier =
        name: parser: servers:
        language name {
          command = "prettier";
          args = [
            "--parser"
            parser
          ];
        } servers;
    in
    {
      home.packages = [ helix-darwin-app ];

      programs.helix = {
        enable = true;
        defaultEditor = false;
        settings = {
          theme = "vesper";
          editor = {
            auto-completion = true;
            bufferline = "multiple";
            completion-trigger-len = 2;
            line-number = "absolute";
            mouse = false;
            auto-save.focus-lost = true;
            cursor-shape = {
              insert = "bar";
              normal = "block";
              select = "underline";
            };
            file-picker.hidden = false;
            inline-diagnostics = {
              cursor-line = "warning";
              other-lines = "error";
            };
            lsp.display-inlay-hints = true;
            soft-wrap.enable = true;
            statusline = {
              center = [ "file-name" ];
              left = [
                "mode"
                "spinner"
              ];
              right = [
                "diagnostics"
                "selections"
                "position"
                "file-encoding"
                "file-line-ending"
                "file-type"
              ];
              separator = "│";
              mode = {
                insert = "INSERT";
                normal = "NORMAL";
                select = "SELECT";
              };
            };
          };
          keys = {
            insert.esc = [
              "collapse_selection"
              "normal_mode"
            ];
            normal = {
              w = [
                "move_next_word_start"
                "collapse_selection"
              ];
              e = [
                "move_next_word_end"
                "collapse_selection"
              ];
              b = [
                "move_prev_word_start"
                "collapse_selection"
              ];
              h = [
                "move_char_left"
                "collapse_selection"
              ];
              j = [
                "move_visual_line_down"
                "collapse_selection"
              ];
              k = [
                "move_visual_line_up"
                "collapse_selection"
              ];
              l = [
                "move_char_right"
                "collapse_selection"
              ];
              space.y = {
                p = [ ":sh printf '%s' '%{buffer_name}' | /usr/bin/pbcopy" ];
                g = [ ":sh ${getExe hx-github-permalink} '%{buffer_name}' %{cursor_line} | /usr/bin/pbcopy" ];
              };
            };
          };
        };
        themes.vesper = {
          keyword.fg = p.blue;
          "keyword.control".fg = p.magenta;
          "keyword.operator".fg = p.accent;
          function.fg = p.accent;
          "function.builtin".fg = p.yellow;
          "function.macro".fg = p.magenta;
          string.fg = p.green;
          "string.regexp".fg = p.cyan;
          "string.special".fg = p.yellow;
          type.fg = p.yellow;
          "type.builtin".fg = p.yellow;
          constructor.fg = p.accent;
          constant.fg = p.accent;
          "constant.numeric".fg = p.accent;
          "constant.character.escape".fg = p.cyan;
          comment = {
            fg = p.muted;
            modifiers = [ "italic" ];
          };
          operator.fg = p.white;
          punctuation.fg = p.white;
          "punctuation.delimiter".fg = p.white;
          "punctuation.bracket".fg = p.muted;
          variable.fg = p.foreground;
          "variable.builtin".fg = p.cyan;
          "variable.parameter" = {
            fg = p.foreground;
            modifiers = [ "italic" ];
          };
          attribute.fg = p.yellow;
          namespace.fg = p.blue;
          tag.fg = p.accent;
          label.fg = p.magenta;
          "markup.heading" = {
            fg = p.accent;
            modifiers = [ "bold" ];
          };
          "markup.bold".modifiers = [ "bold" ];
          "markup.italic".modifiers = [ "italic" ];
          "markup.link.url" = {
            fg = p.green;
            underline.style = "line";
          };
          "markup.raw".fg = p.green;

          "ui.background" = {
            fg = p.foreground;
            bg = p.background;
          };
          "ui.text".fg = p.foreground;
          "ui.text.focus" = {
            fg = p.background;
            bg = p.accent;
            modifiers = [ "bold" ];
          };
          "ui.text.inactive".fg = p.muted;
          "ui.selection".bg = p.selection;
          "ui.cursor" = {
            fg = p.background;
            bg = p.foreground;
          };
          "ui.cursor.primary" = {
            fg = p.background;
            bg = p.accent;
          };
          "ui.cursor.match" = {
            fg = p.accent;
            modifiers = [ "underlined" ];
          };
          "ui.cursorline.primary".bg = p.highlight;
          "ui.linenr".fg = p.muted;
          "ui.linenr.selected" = {
            fg = p.accent;
            modifiers = [ "bold" ];
          };
          "ui.gutter".bg = p.background;
          "ui.statusline" = {
            fg = p.white;
            bg = p.modeline;
          };
          "ui.statusline.inactive" = {
            fg = p.muted;
            bg = p.modeline;
          };
          "ui.statusline.normal" = {
            fg = p.background;
            bg = p.accent;
            modifiers = [ "bold" ];
          };
          "ui.statusline.insert" = {
            fg = p.background;
            bg = p.green;
            modifiers = [ "bold" ];
          };
          "ui.statusline.select" = {
            fg = p.background;
            bg = p.blue;
            modifiers = [ "bold" ];
          };
          "ui.bufferline" = {
            fg = p.muted;
            bg = p.modeline;
          };
          "ui.bufferline.active" = {
            fg = p.foreground;
            bg = p.highlight;
            modifiers = [ "bold" ];
          };
          "ui.popup" = {
            fg = p.foreground;
            bg = p.modeline;
          };
          "ui.window".fg = p.border;
          "ui.help" = {
            fg = p.foreground;
            bg = p.modeline;
          };
          "ui.menu" = {
            fg = p.foreground;
            bg = p.modeline;
          };
          "ui.menu.selected" = {
            fg = p.background;
            bg = p.accent;
            modifiers = [ "bold" ];
          };
          "ui.virtual.inlay-hint" = {
            fg = p.muted;
            bg = p.highlight;
          };
          "ui.virtual.whitespace".fg = p.border;

          error.fg = p.red;
          warning.fg = p.yellow;
          info.fg = p.blue;
          hint.fg = p.muted;
          "diagnostic.error".underline = {
            color = p.red;
            style = "curl";
          };
          "diagnostic.warning".underline = {
            color = p.yellow;
            style = "curl";
          };
          "diagnostic.info".underline = {
            color = p.blue;
            style = "curl";
          };
          "diagnostic.hint".underline = {
            color = p.muted;
            style = "curl";
          };
          "diagnostic.unnecessary".modifiers = [ "dim" ];
          "diagnostic.deprecated".modifiers = [ "crossed_out" ];

          "diff.plus".fg = p.green;
          "diff.minus".fg = p.red;
          "diff.delta".fg = p.accent;
        };
        languages = {
          language-server = {
            nixd.command = "nixd";
            lua-language-server.command = "lua-language-server";
            gopls.config.staticcheck = true;
            rust-analyzer.config.check.command = "clippy";
            ruff = {
              command = "ruff";
              args = [ "server" ];
            };
            ty = {
              command = "ty";
              args = [ "server" ];
            };
            lean = {
              command = "lake";
              args = [ "serve" ];
            };
          };
          language = [
            (language "nix" { command = "nixfmt"; } [ "nixd" ])
            (
              (language "rust" { command = "rustfmt"; } [ "rust-analyzer" ])
              // {
                debugger = {
                  name = "lldb-dap";
                  transport = "stdio";
                  command = "lldb-dap";
                  templates = [
                    {
                      name = "binary";
                      request = "launch";
                      completion = [
                        {
                          name = "binary";
                          completion = "filename";
                        }
                      ];
                      args.program = "{0}";
                    }
                  ];
                };
              }
            )
            (language "go" { command = "gofumpt"; } [ "gopls" ])
            (language "python"
              {
                command = "ruff";
                args = [
                  "format"
                  "-"
                ];
              }
              [
                "ty"
                "ruff"
              ]
            )
            {
              name = "lua";
              language-servers = [ "lua-language-server" ];
            }
            (prettier "typescript" "typescript" [ "typescript-language-server" ])
            (prettier "javascript" "babel" [ "typescript-language-server" ])
            (language "haskell" { command = "fourmolu"; } [ "haskell-language-server" ])
            {
              name = "lean";
              roots = [
                "lakefile.lean"
                "lakefile.toml"
                "lean-toolchain"
              ];
              language-servers = [ "lean" ];
              auto-format = false;
            }
            (language "zig" {
              command = "zig";
              args = [
                "fmt"
                "--stdin"
              ];
            } [ "zls" ])
            (language "java" {
              command = "google-java-format";
              args = [ "-" ];
            } [ "jdtls" ])
            (prettier "json" "json" [ "vscode-json-language-server" ])
            (prettier "html" "html" [ "vscode-html-language-server" ])
            (prettier "css" "css" [ "vscode-css-language-server" ])
            (prettier "yaml" "yaml" [ "yaml-language-server" ])
          ];
        };
      };
    };
}
