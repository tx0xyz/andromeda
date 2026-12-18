---
name: nix-install-package
description: Install or enable a program on this NixOS system declaratively (Andromeda flake in /etc/nixos). Use when the user asks to install, add, enable or set up any program, service, or tool.
---

Never install imperatively. Add the program to the flake config. Read `nix-config-conventions` first if you have not.

1. **Find the package.** `nh search <name>` or `nix search nixpkgs <name>`. Confirm attribute name and whether it is unfree (unfree needs an entry in `andromeda.unfreePackages` inside the enabling module or `home/default.nix`, never global `allowUnfree`).
2. **Look for a module before a bare package** (see `nix-search-options`): `programs.<name>` / `services.<name>` in NixOS, `programs.<name>` in home-manager. Prefer the module.
3. **Check existing sibling modules and Andromeda helpers first.**
   - For Firejail-wrapped Wayland desktop apps, use `andromeda.firejail.apps.<name>` (see `modules/desktop/spotify.nix`, `modules/desktop/google-chrome.nix`, `modules/desktop/chatgpt.nix`).
   - For GUI-rewritten user configs that must stay writable: use `lib.hm.generators.mkImpureConfigMerger` for JSON/YAML/TOML (see `home/programs/dms/default.nix`, `home/programs/heroic.nix`), `qt.kde.settings` for KDE/KConfig (see `home/programs/dolphin.nix`, `home/programs/qt/default.nix`), or `pkgs.crudini` for plain INI files (`home/programs/obs-studio.nix`, `home/programs/qbittorrent.nix`, `home/programs/pineconemc.nix`).
4. **Pick the layer, profile guard, and file shape.**
   - Needs root, a daemon, kernel/driver, groups, firewall -> system layer: `modules/<area>/<name>.nix` (guard with `lib.mkIf config.andromeda.profiles.<profile>.enable` if optional).
   - Simple, self-contained user-level program -> `home/programs/<name>.nix` (guard with `lib.mkIf osConfig.andromeda.profiles.<profile>.enable` if optional).
   - Complex program, program with separately configured plugins, or program with raw config files -> `home/programs/<name>/default.nix` with sibling modules and raw config files (not named `*.nix`) beside it.
   - A flake-provided module (own flake input) -> add the input in `flake.nix` with `inputs.nixpkgs.follows = "nixpkgs"` (exception: `inputs.aurora` intentionally omits `follows` to preserve its binary cache), import its module at top level inside the program's own file, and guard `config = lib.mkIf ...`.
5. Files are auto-imported by `umport`; do not add them to any import list.
6. Run `nixfmt`, `git add` (flakes ignore untracked files), `nixos-rebuild dry-build --flake /etc/nixos#<host>` (e.g. `#orion` or `#apollo`), and `git commit` (`feat: add <name>`) as **separate** commands so prefix-based auto-approval works cleanly.
7. Tell the user to apply with `nh os switch` when ready; do not apply yourself.
