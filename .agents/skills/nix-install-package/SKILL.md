---
name: nix-install-package
description: Install or enable a program on this NixOS system declaratively (flake in /etc/nixos). Use when the user asks to install, add, enable or set up any program, service, or tool.
---

Never install imperatively. Add the program to the flake config. Read `nix-config-conventions` first if you have not.

1. **Find the package.** `nh search <name>` or `nix search nixpkgs <name>`. Confirm attribute name and that it is not unfree (unfree needs an allow entry in `allowUnfreePredicate` in `hosts/orion/default.nix`, never global `allowUnfree`).
2. **Look for a module before a bare package** (see `nix-search-options`): `programs.<name>` / `services.<name>` in NixOS, `programs.<name>` in home-manager. Prefer the module.
3. **Check existing sibling modules first.** Before writing a new module (especially for Firejail wrappers, desktop apps, or services), inspect similar modules in `/etc/nixos/modules/` (e.g., `spotify.nix`, `google-chrome.nix`, `chatgpt.nix`) and `/etc/nixos/home/programs/` to reuse established host patterns.
4. **Pick the layer and the file shape.**
   - Needs root, a daemon, kernel/driver, groups, firewall -> system layer: new file `modules/<area>/<name>.nix` (NixOS module).
   - Simple, self-contained user-level program -> `home/programs/<name>.nix`.
   - Complex program, program with separately configured plugins, or program with raw config files -> use `home/programs/<name>/default.nix` for the main module and keep sibling modules and raw config files beside it. Map raw files (not named `*.nix`) via `xdg.configFile` / `home.file`.
   - A flake-provided module (own flake input) -> add the input in `flake.nix` with `inputs.nixpkgs.follows = "nixpkgs"`, import its module inside the program's own file.
5. Files are auto-imported by `umport`; do not add them to any import list.
6. Run `nixfmt`, `git add` (flakes ignore untracked files), `nixos-rebuild dry-build --flake /etc/nixos#orion`, and `git commit` (`feat: add <name>`) as **separate** commands so prefix-based auto-approval works cleanly.
7. Tell the user to apply with `nh os switch` when ready; do not apply yourself.
