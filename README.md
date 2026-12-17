# Andromeda

Modular NixOS & Home Manager configuration built with [flake-parts](https://flake.parts/) and [`umport`](https://github.com/yunfachi/nypkgs).

## Layout

```text
flake.nix, parts/hosts.nix   # Flake inputs and `mkHost` host factory
hosts/<host>/                # Machine-specific hardware, storage, monitors, and profile flags
modules/                     # System (NixOS) modules, auto-imported via umport
home/                        # Home Manager configuration, auto-imported via umport
flakes/                      # Local subflakes (e.g. `lsw`)
```

## Features

- **Per-host opt-in profiles (`andromeda.*`)**: `desktop`, `gaming`, `vr`, `ai`, `podman`, `lsw`, `android`, `bluetooth`, `solaar`, `u2f`, plus `andromeda.boot.*` (`secureBoot`, `zenKernel`, `tmpfs`, `plymouth`).
- **Build-time Material 3 theming**: `stylix` + `matugen` palette generation from `andromeda.theme.image`, applied across Hyprland, DMS, GTK, Qt (`Darkly` + `qt6ct`), Neovim (`nvf`), `vesktop`, `mpv`, and `zathura`.
- **Secure Boot & Impermanence-ready**: `lanzaboote` UKI, LUKS2 + FIDO2 unlock, LVM + compressed `btrfs` subvolumes, and Firejail sandboxing for desktop apps.

## Out-of-Store Prerequisites

Secrets and mutable user state are intentionally kept outside the repository and the Nix store:

- `/etc/secrets/<user>.passwd` — hashed user password (`andromeda.user.hashedPasswordFile`)
- `/etc/cryptsetup-keys.d/` — secondary LUKS keyfiles
- `/var/lib/sbctl` — Secure Boot PKI keys for `lanzaboote`
- `/vault/` — optional persistent user data & SSH keys/hosts (`andromeda.user.vault.enable`)
  - Private SSH hosts are included from `/vault/ssh/hosts.conf` (or `~/.ssh/hosts.conf` when vault is disabled).

## Usage

```bash
# Dry-build host configuration
nixos-rebuild dry-build --flake /etc/nixos#orion

# Apply configuration
nh os switch /etc/nixos
```
