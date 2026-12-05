# NixOS Configuration Repository (`orion`)

This repository is the NixOS flake for host `orion` (`/etc/nixos`, branch `master`).

## Rules when changing the system configuration

- Declare everything in the flake; never install or configure things imperatively (`nix-env`, `nix profile`, editing files in `/etc`).
- A local Git commit is mandatory for every change in `/etc/nixos`, even if the user did not explicitly ask for one. Do not include unrelated changes. Use one Conventional Commit per logical change (`feat:`, `fix:`, `refactor:`, `docs:`, `chore:`). Never push.
- Run `nixos-rebuild dry-build --flake /etc/nixos#orion` before committing. If it fails or is blocked, report why the changes remain uncommitted. After committing, verify with `git status` and report the commit hashes.
- Never apply the configuration (`nh os switch`, `nixos-rebuild switch`, `boot`, `test`) unless the user explicitly asks.
- Read the relevant skill under `.agents/skills/nix-*/SKILL.md` before installing programs or editing the config.
- Use a dedicated directory (`home/programs/<name>/default.nix`) for a program with complex Nix configuration or separately configured plugins (e.g., `hyprland/`, `nvf/`, `pi/`). Keep the main module, sibling modules, and raw config files together.
- Run `nixfmt`, `git add`, `nixos-rebuild dry-build`, and `git commit` as separate simple commands (do not chain them with `&&` or `$(...)`) so prefix-based permission rules match cleanly.
