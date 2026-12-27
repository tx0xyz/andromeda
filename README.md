# Andromeda

Modular NixOS & Home Manager configuration built with [flake-parts](https://flake.parts/) and [`umport`](https://github.com/yunfachi/nypkgs).

## Layout

```text
flake.nix, parts/hosts.nix   # Flake inputs and `mkHost` host factory
hosts/common.nix             # Shared user, domain, and peripheral defaults
hosts/<host>/                # Machine-specific hardware, storage, monitors, DMS layout, and profile flags (orion, apollo)
modules/                     # System (NixOS) modules, auto-imported via umport
home/                        # Home Manager configuration, auto-imported via umport
packages/                    # Local package derivations (e.g. `accel-virt.nix`)
```

## Features

- **Per-host opt-in profiles (`andromeda.*`)**: `desktop`, `gaming`, `vr`, `ai`, `podman`, `libvirt`, `accelVirt`, `android`, `bluetooth`, `solaar`, `u2f`, `syncthing`, `easyeffects`, `flatpak`, `kanata`, plus `andromeda.boot.*` (`loader`, `efiSysMountPoint`, `secureBoot`, `zenKernel`, `tmpfs`, `plymouth`), `andromeda.gaming.*` (`gamesDir`, `amdGpuDevice`, `pineconemc.{minMemAlloc,maxMemAlloc}`), and `andromeda.keyboard.{kbOptions,deviceKbOptions}`.
- **Build-time Material 3 theming**: `stylix` + `matugen` palette generation from `andromeda.theme.image`, applied across Hyprland, DMS, GTK, Qt (`Darkly` + `qt6ct-kde`), Kitty, Neovim (`nvf`), `yazi`, `antigravity`, `steam`, `vesktop`, `mpv`, `zathura`, and `vscode`.
- **Single-`nixpkgs` multi-host architecture**: Both `x86_64` desktop `orion` (`lanzaboote` UKI, LUKS2 + FIDO2 unlock, LVM + compressed `btrfs` subvolumes, YubiKey U2F PAM) and `aarch64` Apple Silicon laptop `apollo` (MacBook Pro 14" M1 Pro via NixOS Aurora + Touch ID/FIDO2) evaluate against the single root `inputs.nixpkgs` (`nixos-unstable`), with Firejail sandboxing for desktop apps.

## Apollo & NixOS Aurora Architecture

`apollo` runs on the same root `inputs.nixpkgs` (`nixos-unstable`) as `orion` while keeping `inputs.aurora` **without** `inputs.nixpkgs.follows` (Aurora's *Bring your own Nixpkgs* model) so binary cache hits on `https://pkgs.aurorasilicon.org/nixos-aurora/cache` are preserved:

- **Module composition (`hosts/apollo/hardware.nix`)**: imports `inputs.aurora.nixosModules.hardware`, `inputs.aurora.nixosModules.installed` (with minimal compatibility option shims for `boot.m1n1CustomLogo`, `boot.m1n1ExtraOptions`, and `hardware.asahi.pkgs.uboot-asahi`), internal Aurora modules (`sep`, `fido`, `power-budget`, `btsync`, `cec`, `camera-denoise`, `system-fixes`, `nixpkgs-grub`, `dbus`, `steam`), and local compatibility wrappers for `boot-splash`, `fex-mesa`, and `flatpak`.
- **Surgical additive overlay & scoped `.package` overrides**: pulls prebuilt cached Aurora binaries (`m1n1`/`aura`, `uboot-asahi`, `aurora-*`, `libfprint`, `fprintd`, `plymouth-theme-aurora`, `steam`, `fex`, `aurora-fex-mesa`, `aurora-flatpak-gl`, and patched Apple trackpad `libinput` — Variant B), lazily evaluates tiny host-ABI packages (`aurora-touchid-rearm`, `aurora-stage2`), swaps service packages in scope (`fprintd`, `upower`, `power-profiles-daemon`, `plymouth`), applies Apple Silicon GameMode defaults (`schedutil`, P-core pinning), and enforces `glibc` and Mesa commit ABI assertions.
- **Gaming & Flatpak on `apollo`**: `andromeda.profiles.gaming` and `andromeda.profiles.flatpak` are enabled on `apollo` (with `steamWithMillennium`, `proton-ge-bin`, `home/programs/steam.nix`, and `home/programs/heroic.nix` gated to `x86_64`), providing Aurora's native ARM64 Steam + `Aurora-Proton11-9`, MangoHud, PineconeMC, FEX + `aurora-fex-mesa`, and Flatpak + `aurora-flatpak-gl`.
- **Keyboard & DMS on `apollo`**: `andromeda.profiles.kanata` (`modules/kanata.nix`) remaps `Apple SPI Keyboard` (`Fn/Globe` tap via `KEY_FN = 464` -> `slck` / XKB `grp:sclk_toggle` scoped to the `kanata` virtual device while preserving native `hid_apple` `Fn` combos and `Left Ctrl <-> Caps Lock`; other keyboards keep `grp:caps_toggle`). `hosts/apollo/dms.nix` configures a notch-aware top bar flush to the screen edges with square corners (`spacing = 0`, `squareCorners = true`).
- **Touch ID & OpenSSH**: `modules/security/touchid.nix` enables Touch ID PAM and wires `aurora-touchid-rearm` into `doas` and `dankshell` when `pkgs ? aurora-touchid-rearm` (leaving `login` password-first after reboot). `modules/openssh.nix` no longer needs an `aurora.openssh.startAtBoot` shim because `aurora.nixosModules.hardware` does not disable `sshd`.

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
nixos-rebuild dry-build --flake /etc/nixos#apollo

# Apply configuration
nh os switch /etc/nixos
```
