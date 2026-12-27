---
name: nix-config-conventions
description: Layout and conventions of the Andromeda /etc/nixos flake (andromeda.* options, modules vs home, umport, programs layout). Read before adding or moving any config file.
---

```
flake.nix, parts/hosts.nix          # Andromeda flake inputs and `mkHost` host factory
hosts/common.nix                    # shared user, domain, and peripheral defaults across hosts
hosts/<host>/                       # machine-specific: hardware, storage, monitors, DMS layout, profile flags (orion, apollo)
modules/options.nix                 # shared `andromeda.*` option schema (user, boot, profiles, monitors, dms, unfreePackages, solaar, gaming, obs, easyeffects, btop, theme)
modules/nix.nix                     # nix.settings + allowUnfreePredicate driven by `andromeda.unfreePackages`
modules/security/firejail.nix       # `andromeda.firejail.apps` helper for sandboxed Wayland desktop apps
modules/**.nix                      # system (NixOS) modules, auto-imported with umport
home/default.nix                    # home-manager wiring for `andromeda.user.name` + HM unfreePackages; umports every other file in home/
home/vault.nix                      # optional `/vault` symlinks + xdg.userDirs (gated by `andromeda.user.vault.enable`)
home/programs/<name>.nix            # simple, self-contained program configuration
home/programs/<name>/default.nix    # main module for a complex program or one with sibling modules
home/programs/<name>/<part>.nix     # sibling/plugin module next to its program's main module
packages/                           # local package derivations (e.g. `libappindicator-gtk2.nix`)
AGENTS.md, .agents/skills/nix-*/    # repo-local agent instructions and NixOS skills
```

- Both `orion` (`x86_64-linux`) and `apollo` (`aarch64-linux`) evaluate against the single root `inputs.nixpkgs` (`nixos-unstable`). Keep `inputs.aurora` **without** `inputs.nixpkgs.follows` so `https://pkgs.aurorasilicon.org/nixos-aurora/cache` binary cache hits are preserved.
- `hosts/apollo/hardware.nix` integrates Apple Silicon support via `inputs.aurora.nixosModules.hardware` + `installed` (with compat option shims) + internal Aurora modules (`sep`, `fido`, `power-budget`, `btsync`, `cec`, `camera-denoise`, `system-fixes`, `nixpkgs-grub`, `dbus`, `steam`, plus compat wrappers for `boot-splash`, `fex-mesa`, `flatpak`), a surgical additive overlay (cached `aurora-*`/`m1n1`/`uboot-asahi`/`libfprint`/`fprintd`/`libinput` Variant B/`steam`/`fex`/`aurora-fex-mesa`/`aurora-flatpak-gl` + lazy `aurora-touchid-rearm`/`aurora-stage2`), scoped `.package` overrides (`fprintd`, `upower`, `power-profiles-daemon`, `plymouth`), Apple Silicon GameMode defaults, and `glibc`/Mesa commit ABI assertions. `modules/gaming/steam.nix`, `home/programs/steam.nix`, and `home/programs/heroic.nix` gate x86-only pieces (`steamWithMillennium`, `proton-ge-bin`, Heroic FHS) to `isx86_64`. `modules/security/touchid.nix` wires `aurora-touchid-rearm` into `doas` and `dankshell` PAM when `pkgs ? aurora-touchid-rearm`; `modules/openssh.nix` needs no `aurora.openssh.startAtBoot` shim.
- `umport` (github:yunfachi/nypkgs) imports EVERY `.nix` file under `modules/` and `home/` recursively. No aggregator `default.nix` files; a new file is picked up automatically.
- Optional features are toggled per host via `andromeda.profiles.*` / `andromeda.boot.*` (all opt-in, default `false`): wrap system modules with `lib.mkIf config.andromeda.*` and Home Manager modules with `lib.mkIf osConfig.andromeda.*`. Keep `imports = [ ... ];` at the top level outside `lib.mkIf`.
- Declare unfree package names via `andromeda.unfreePackages = [ "..." ];` inside the module that enables them (or in `home/default.nix` for Home Manager packages). Never set global `allowUnfree = true`.
- Give complex program configurations a dedicated directory (e.g. `hyprland/`, `nvf/`). Keep the main module, sibling modules, and related raw config files together; do not add top-level `<program>-<plugin>.nix` files.
- A program's `default.nix` configures the program itself; it does not import sibling `.nix` modules because `umport` already discovers them.
- Raw config files inside a program directory must not end in `.nix`.
- System modules go in `modules/`, home-manager modules in `home/`; never mix them.
- Keep out-of-store/mutable state to a minimum and document why it exists: `/vault` symlinks (`home/vault.nix`, `zen.nix`), impure JSON/YAML/TOML mergers (`mkImpureConfigMerger` in `dms/default.nix` for `session.json`, `ai/antigravity.nix`, `heroic.nix`, `obs-studio.nix`, `steam.nix`; HM `mutableSettings`/`mutableUserSettings` in `ai/codex.nix`, `ai/t3code.nix`, `ai/antigravity.nix`, `vesktop.nix`), INI mergers (`crudini` in `obs-studio.nix`, `qbittorrent.nix`, `pineconemc.nix`), and KDE KConfig (`qt.kde.settings` in `dolphin.nix`, `qt/default.nix`).
- New files must be `git add`ed before building (flakes ignore untracked files).
- Format with `nixfmt`; keep code, comments, and commit messages in English.
