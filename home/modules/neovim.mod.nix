{ inputs, ... }:

{
  perSystem =
    { lib, pkgs, ... }:
    let
      vp = pkgs.vimPlugins;

      prism = pkgs.vimUtils.buildVimPlugin {
        pname = "prism";
        version = "2024-10-12";
        src = pkgs.fetchFromGitHub {
          owner = "chadcat7";
          repo = "prism";
          rev = "b3a27aa45ce7af0d0f1ddf88b78bf06eca4f13cd";
          hash = "sha256-nEp4yfuV6lpLyx6ZV4SH3/b7rNHkqOu9nWG1c7ZF8Fw=";
        };
        nvimSkipModules = [
          "prism.picker"
          "prism.highlights.diags"
          "prism.highlights.cmp"
        ];
      };

      treesitter = vp.nvim-treesitter.withPlugins (p: [
        p.astro
        p.bash
        p.css
        p.dockerfile
        p.go
        p.haskell
        p.html
        p.java
        p.javascript
        p.json
        p.lua
        p.markdown
        p.markdown_inline
        p.nix
        p.python
        p.rust
        p.toml
        p.tsx
        p.typescript
        p.vim
        p.vimdoc
        p.yaml
        p.zig
      ]);

      treesitterParsers = pkgs.symlinkJoin {
        name = "nvim-treesitter-parsers";
        paths = treesitter.dependencies;
      };

      lazyPlugins = pkgs.linkFarm "dots-nvim-plugins" {
        "Comment.nvim" = vp.comment-nvim;
        "LuaSnip" = vp.luasnip;
        "cmp-buffer" = vp.cmp-buffer;
        "cmp-nvim-lsp" = vp.cmp-nvim-lsp;
        "cmp-nvim-lua" = vp.cmp-nvim-lua;
        "cmp-path" = vp.cmp-path;
        "cmp_luasnip" = vp.cmp_luasnip;
        "conform.nvim" = vp.conform-nvim;
        "friendly-snippets" = vp.friendly-snippets;
        "gitsigns.nvim" = vp.gitsigns-nvim;
        "indent-blankline.nvim" = vp.indent-blankline-nvim;
        "lazy.nvim" = vp.lazy-nvim;
        "mini.starter" = vp.mini-starter;
        "nvim-autopairs" = vp.nvim-autopairs;
        "nvim-cmp" = vp.nvim-cmp;
        "nvim-colorizer.lua" = vp.nvim-colorizer-lua;
        "nvim-tree.lua" = vp.nvim-tree-lua;
        "nvim-treesitter" = vp.nvim-treesitter;
        "nvim-ts-autotag" = vp.nvim-ts-autotag;
        "nvim-web-devicons" = vp.nvim-web-devicons;
        "plenary.nvim" = vp.plenary-nvim;
        "prism" = prism;
        "telescope-ui-select.nvim" = vp.telescope-ui-select-nvim;
        "telescope.nvim" = vp.telescope-nvim;
        "todo-comments.nvim" = vp.todo-comments-nvim;
        "toggleterm.nvim" = vp.toggleterm-nvim;
        "vim-astro" = vp.vim-astro;
        "vim-nix" = vp.vim-nix;
        "vim-prisma" = vp.vim-prisma;
        "yuck.vim" = vp.yuck-vim;
      };

      configDir = pkgs.runCommandLocal "dots-nvim-config" { } ''
        mkdir -p "$out/lua/dots"
        cp -R ${./neovim/config}/. "$out/"
        chmod -R u+w "$out"
        rm -f "$out/init.lua" "$out/lazy-lock.json"
        cp ${./neovim/lsp.lua} "$out/lua/dots/lsp.lua"
      '';

      extraRuntimePackages = [
        pkgs.fd
        pkgs.ripgrep
        pkgs.stylua
        pkgs.nixfmt
        pkgs.nixd
        pkgs.lua-language-server
      ];

      initLua = ''
        vim.g.dots_config_dir = ${builtins.toJSON "${configDir}"}
        vim.g.dots_plugin_dir = ${builtins.toJSON "${lazyPlugins}"}
        vim.g.dots_lazy_path = ${builtins.toJSON "${vp.lazy-nvim}"}
        vim.g.dots_treesitter_parsers = ${builtins.toJSON "${treesitterParsers}"}
        vim.g.dots_treesitter_runtime = ${builtins.toJSON "${vp.nvim-treesitter}/runtime"}

        vim.opt.rtp:prepend(vim.g.dots_config_dir)
        vim.opt.rtp:append(vim.g.dots_treesitter_parsers)
        vim.opt.rtp:append(vim.g.dots_treesitter_runtime)

        ${builtins.readFile ./neovim/config/init.lua}

        vim.api.nvim_create_autocmd("VimEnter", {
          group = vim.api.nvim_create_augroup("DotsLspStartup", { clear = true }),
          once = true,
          callback = function()
            require("dots.lsp")
          end,
        })
      '';

    in
    {
      packages.nvim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
        luaRcContent = initLua;
        withPython3 = false;
        withRuby = false;
        withNodeJs = false;
        wrapperArgs = [
          "--suffix"
          "PATH"
          ":"
          (lib.makeBinPath extraRuntimePackages)
        ];
      };
    };

  flake.homeModules.neovim =
    { pkgs, ... }:
    {
      home.packages = [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.nvim
      ];
    };
}
