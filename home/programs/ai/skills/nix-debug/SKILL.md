---
name: nix-debug
description: Diagnose NixOS/home-manager evaluation and build errors in this flake. Use when a rebuild fails, an option is missing, there is infinite recursion, a collision, or an hm-bak conflict.
---

- Get the real error: `nixos-rebuild dry-build --flake /etc/nixos#orion --show-trace` (add `-L` for build logs).
- **"path ... does not exist" / option not defined for a new file:** the file is untracked; `git add` it.
- **Infinite recursion:** usually `config`/`pkgs` used inside `imports`, or the same name used for a module arg and a local. Use `specialArgs`/`extraSpecialArgs` values (`inputs`, `umport`) in `imports`, not `config`.
- **Option does not exist:** check the module is imported and the option name with `nix-search-options`.
- **home-manager "would be clobbered":** an existing real file blocks a managed one; `backupFileExtension = "hm-bak"` renames it to `*.hm-bak` at activation. Check the backup before deleting.
- **Package collision / why is X in the closure:** `nix why-depends /run/current-system nixpkgs#<pkg>`.
- **Unfree package refused:** add its name to `allowUnfreePredicate` in `hosts/orion/default.nix`.
- Do not "fix" by disabling checks or pinning random inputs; find the cause and report what was ruled out.
