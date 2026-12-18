# Andromeda NixOS Configuration Repository

This repository is the **Andromeda** NixOS flake (`/etc/nixos`, branch `master`), targeting hosts `orion` and `apollo` (with shared defaults in `hosts/common.nix`) via composable `andromeda.*` options.

## Rules when changing the system configuration

- Declare everything in the flake; never install or configure things imperatively (`nix-env`, `nix profile`, editing files in `/etc`).
- A local Git commit is mandatory for every change in `/etc/nixos`, even if the user did not explicitly ask for one. Do not include unrelated changes. Use one Conventional Commit per logical change (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`). Never push.
- Run `nixos-rebuild dry-build --flake /etc/nixos#<host>` (e.g. `#orion` or `#apollo`) before committing. If it fails or is blocked, report why the changes remain uncommitted. After committing, verify with `git status` and report the commit hashes.
- Never apply the configuration (`nh os switch`, `nixos-rebuild switch`, `boot`, `test`) unless the user explicitly asks.
- Read the relevant skill under `.agents/skills/nix-*/SKILL.md` before installing programs or editing the config.
- Guard optional modules with `andromeda.profiles.*` (`config.andromeda.*` in `modules/`, `osConfig.andromeda.*` in `home/`). Register unfree package names via `andromeda.unfreePackages` (in `modules/` or in `home/default.nix` for Home Manager packages) and Firejail desktop apps via `andromeda.firejail.apps`. For GUI-rewritten JSON/YAML/TOML user configs that must stay writable, use `lib.hm.generators.mkImpureConfigMerger`.
- Use a dedicated directory (`home/programs/<name>/default.nix`) for a program with complex Nix configuration or separately configured plugins (e.g., `hyprland/`, `nvf/`). Keep the main module, sibling modules, and raw config files together.
- Run `nixfmt`, `git add`, `nixos-rebuild dry-build`, and `git commit` as separate simple commands (do not chain them with `&&` or `$(...)`) so prefix-based permission rules match cleanly.
