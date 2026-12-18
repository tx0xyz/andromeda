---
name: nix-rebuild
description: Build, check, apply or roll back the NixOS configuration with nh. Use when the user asks to rebuild, switch, test, apply changes, or roll back.
---

Tools: `nh` (flake defaults to `/etc/nixos`) and `nom` for build output.

- **Check without side effects** (always allowed): `nixos-rebuild dry-build --flake /etc/nixos#<host>` (e.g. `#orion` or `#apollo`), or `nh os build` (shows a closure diff).
- **Apply** (only when the user explicitly asks): `nh os switch`. Use `nh os test` to activate without making it the boot default, `nh os boot` to apply on next boot.
- Commit the config before applying so the generation matches a commit.
- If `nh` is not available yet: `nix run nixpkgs#nh -- os switch /etc/nixos -H <host>` (e.g. `orion` or `apollo`).
- **Roll back:** `doas nixos-rebuild switch --rollback` or choose an older generation in the boot menu. Home-manager conflicts leave `*.hm-bak` files; inspect them before deleting.
- Privilege escalation is `doas` (`sudo` is a shim to doas); `nh` handles it itself.
