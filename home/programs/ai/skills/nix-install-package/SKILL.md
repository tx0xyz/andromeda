---
name: nix-install-package
description: Install or enable a program on this NixOS system declaratively (flake in /etc/nixos). Use when the user asks to install, add, enable or set up any program, service, or tool.
---

Never install imperatively. Add the program to the flake config. Read `nix-config-conventions` first if you have not.

1. **Find the package.** `nh search <name>` or `nix search nixpkgs <name>`. Confirm attribute name and that it is not unfree (unfree needs an allow entry in `allowUnfreePredicate` in `hosts/orion/default.nix`, never global `allowUnfree`).
2. **Look for a module before a bare package** (see `nix-search-options`): `programs.<name>` / `services.<name>` in NixOS, `programs.<name>` in home-manager. Prefer the module.
3. **Pick the layer and the file shape.**
   - Needs root, a daemon, kernel/driver, groups, firewall -> system layer: new file `modules/<area>/<name>.nix` (NixOS module).
   - User-level program -> home layer: `home/programs/<name>.nix`.
   - Program has NO usable Nix options and needs raw config files -> directory `home/programs/<name>/default.nix` with the raw files beside it (not named `*.nix`), mapped via `xdg.configFile` / `home.file`.
   - A flake-provided module (own flake input) -> add the input in `flake.nix` with `inputs.nixpkgs.follows = "nixpkgs"`, import its module inside the program's own file.
4. Files are auto-imported by `umport`; do not add them to any import list.
5. `git add` new files (flakes ignore untracked files), run `nixos-rebuild dry-build --flake /etc/nixos#orion`, commit (`feat: add <name>`).
6. Tell the user to apply with `nh os switch` when ready; do not apply yourself.
