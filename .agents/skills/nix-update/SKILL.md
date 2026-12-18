---
name: nix-update
description: Update flake inputs (flake.lock) of the NixOS config safely. Use when the user asks to update or upgrade the system, nixpkgs, or a specific input.
---

1. Make sure `git status` is clean in `/etc/nixos`.
2. Update: `nix flake update` (all) or `nix flake update <input>` (e.g. `nixpkgs`, `aurora`, `zen-browser`).
   - Both `orion` and `apollo` use root `inputs.nixpkgs`, while `inputs.aurora` intentionally has **no** `inputs.nixpkgs.follows` so `https://pkgs.aurorasilicon.org/nixos-aurora/cache` binary cache hits remain intact. Never add `follows` to `aurora`.
3. Build and look at the diff: `nh os build` (or `nixos-rebuild dry-build --flake /etc/nixos#<host>`, e.g. `#orion` and `#apollo`). Summarize notable version changes for the user.
   - For `#apollo`, confirm the `glibc` ABI assertion (`host glibc >= aurora glibc`) passes, Aurora's cached packages (`linux-asahi`, `mesa`, `aurora-pipewire`, `fprintd`, `libinput`, `upower`, `power-profiles-daemon`, `plymouth`) are not queued for local build, and `aquamarine`/`hyprland`/`hyprcapture` + `networkmanager` (WoL patch) evaluate cleanly.
4. If evaluation fails, use `nix-debug`. If an input broke things, revert with `git checkout flake.lock` and update inputs one at a time.
5. Commit `flake.lock` (`chore: update flake inputs` or `chore: update <input>`).
6. Do not apply; tell the user to run `nh os switch` (a reboot may be needed for a kernel update).
