# dots

`nix-darwin` + Home Manager configuration for `prometheus` (`aarch64-darwin`), structured with `flake-parts` and `*.mod.nix` auto-discovery.

```text
.
├── flake.nix                         # flake inputs & *.mod.nix discovery
├── flake.lock
├── checks.mod.nix                    # nix flake check DAG (lint, lua, python, json)
├── development.mod.nix               # devShells & flake templates (#rust, #java, #web, #haskell, #lean, #databases, #university)
├── formatter.mod.nix                 # nixfmt-tree
├── statix.toml
│
├── options/
│   ├── flake-outputs.mod.nix         # typed darwinModules / homeModules exports
│   ├── preferences.mod.nix           # profile identity, fonts & shared palette
│   └── unfree.mod.nix                # allowUnfreePredicate helper
│
├── hosts/
│   └── prometheus/
│       └── prometheus.mod.nix        # host system assembly
│
├── modules/                          # nix-darwin system modules
│   ├── cli-tools.mod.nix
│   ├── darwin-defaults.mod.nix       # macOS defaults, Touch ID sudo, symbolic hotkeys
│   ├── data-tools.mod.nix
│   ├── development-tools.mod.nix
│   ├── fonts.mod.nix
│   ├── helium.mod.nix                # Helium cask + external extensions
│   ├── home-manager.mod.nix
│   ├── homebrew.mod.nix              # pinned nix-homebrew engine, taps, brews & casks
│   ├── java.mod.nix
│   ├── monitoring-tools.mod.nix
│   ├── nix-gc.mod.nix                # weekly root launchd GC daemon
│   ├── nix-tools.mod.nix             # nh, nvd activation diff, linters
│   ├── obs.mod.nix
│   ├── packages.mod.nix
│   ├── pi-package.mod.nix            # pi-coding-agent package
│   └── zen.mod.nix                   # Zen Browser cask + native macOS policies
│
├── home/
│   ├── melqtx.mod.nix                # Home Manager profile assembly
│   └── modules/                      # Home Manager user modules
│       ├── atuin.mod.nix
│       ├── claude-code.mod.nix
│       ├── emacs.mod.nix             # Doom Emacs (Org / Org-roam)
│       ├── emacs/doom.d/
│       ├── fish.mod.nix              # Fish shell + build-time static hooks
│       ├── hammerspoon.mod.nix
│       ├── helium.mod.nix
│       ├── helium/
│       ├── helix.mod.nix
│       ├── helix-app.mod.nix
│       ├── hx-github-permalink.mod.nix
│       ├── language-tools.mod.nix
│       ├── leaf.mod.nix              # Leaf reader + Rex plugin
│       ├── neovim.mod.nix            # Neovim + hash-gated setup & Nix LSPs
│       ├── neovim/
│       ├── nix.mod.nix               # rebuild, check-dots, clean-nix, update-dots
│       ├── nushell.mod.nix
│       ├── pi.mod.nix
│       ├── rex.mod.nix               # Rex terminal bindings & CLI wrapper
│       ├── rex/
│       ├── starship.mod.nix          # Starship + jj-starship prompt
│       ├── sync-pi-setup.mod.nix
│       ├── syncthing.mod.nix
│       ├── tooling.mod.nix           # ssh, fzf, ripgrep, broot, yazi, direnv, zoxide
│       ├── version-control.mod.nix   # Jujutsu, Git, Delta, Mergiraf, Watchman
│       └── zed.mod.nix
│
└── templates/                        # standalone project flake templates
    ├── databases/
    ├── java/
    ├── rust/
    ├── university/
    └── web/
```
