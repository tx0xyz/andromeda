# Andromeda

Modular NixOS & Home Manager configuration built with [flake-parts](https://flake.parts/) and [`umport`](https://github.com/yunfachi/nypkgs).

## Layout

```text
flake.nix, parts/hosts.nix   # Flake inputs and `mkHost` host factory
hosts/common.nix             # Shared user, domain, and peripheral defaults
hosts/<host>/                # Machine-specific hardware, storage, monitors, DMS layout, and profile flags (orion, apollo)
modules/                     # System (NixOS) modules, auto-imported via umport
home/                        # Home Manager configuration, auto-imported via umport
packages/                    # Local package derivations (e.g. `lsw-gpu.nix`)
```

## Features

- **Per-host opt-in profiles (`andromeda.*`)**: `desktop`, `gaming`, `vr`, `ai`, `podman`, `lsw`, `android`, `bluetooth`, `solaar`, `u2f`, `syncthing`, `easyeffects`, plus `andromeda.boot.*` (`secureBoot`, `zenKernel`, `tmpfs`, `plymouth`).
- **Build-time Material 3 theming**: `stylix` + `matugen` palette generation from `andromeda.theme.image`, applied across Hyprland, DMS, GTK, Qt (`Darkly` + `qt6ct`), Kitty, Neovim (`nvf`), `yazi`, `antigravity`, `steam`, `vesktop`, `mpv`, and `zathura`.
- **Multi-host & Secure Boot / Impermanence-ready**: `x86_64` desktop `orion` (`lanzaboote` UKI, LUKS2 + FIDO2 unlock, LVM + compressed `btrfs` subvolumes) and `aarch64` Apple Silicon laptop `apollo` (NixOS Aurora + Touch ID), with Firejail sandboxing for desktop apps.

## Out-of-Store Prerequisites

Secrets and mutable user state are intentionally kept outside the repository and the Nix store:

- `/etc/secrets/<user>.passwd` — hashed user password (`andromeda.user.hashedPasswordFile`)
- `/etc/cryptsetup-keys.d/` — secondary LUKS keyfiles
- `/etc/u2f_keys` — root-owned FIDO2/U2F key mappings (`andromeda.profiles.u2f.enable`)
- `/var/lib/sbctl` — Secure Boot PKI keys for `lanzaboote`
- `/vault/` — optional persistent user data & SSH keys/hosts (`andromeda.user.vault.enable`)
  - Private SSH hosts are included from `/vault/ssh/hosts.conf` (or `~/.ssh/hosts.conf` when vault is disabled).

## Usage

```bash
# Dry-build host configuration (orion or apollo)
nixos-rebuild dry-build --flake /etc/nixos#orion

# Apply configuration
nh os switch /etc/nixos
```
