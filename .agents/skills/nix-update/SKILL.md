---
name: nix-update
description: Update flake inputs (flake.lock) of the NixOS config safely. Use when the user asks to update or upgrade the system, nixpkgs, or a specific input.
---

1. Make sure `git status` is clean in `/etc/nixos`.
2. Update: `nix flake update` (all) or `nix flake update <input>` (e.g. `nixpkgs`, `zen-browser`).
3. Build and look at the diff: `nh os build` (or `nixos-rebuild dry-build --flake /etc/nixos#<host>`, e.g. `#orion` or `#apollo`). Summarize notable version changes for the user.
4. If evaluation fails, use `nix-debug`. If an input broke things, revert with `git checkout flake.lock` and update inputs one at a time.
5. Commit `flake.lock` (`chore: update flake inputs` or `chore: update <input>`).
6. Do not apply; tell the user to run `nh os switch` (a reboot may be needed for a kernel update).
