---
name: nix-debug
description: Diagnose NixOS/home-manager evaluation and build errors in the Andromeda flake. Use when a rebuild fails, an option is missing, there is infinite recursion, a collision, or an hm-bak conflict.
---

- Get the real error: `nixos-rebuild dry-build --flake /etc/nixos#<host> --show-trace` (e.g. `#orion` or `#apollo`; add `-L` for build logs).
- **"path ... does not exist" / option not defined for a new file:** the file is untracked; `git add` it.
- **Infinite recursion:** usually `config`/`pkgs` used inside `imports`, or the same name used for a module arg and a local. Keep `imports = [ ... ];` outside `lib.mkIf`; use `specialArgs`/`extraSpecialArgs` values (`inputs`, `umport`) in `imports`, not `config`.
- **Option does not exist:** check the module is imported and the option name with `nix-search-options`.
- **home-manager "would be clobbered":** an existing real file blocks a managed one; `backupFileExtension = "hm-bak"` renames it to `*.hm-bak` at activation. Check the backup before deleting.
- **Package collision / why is X in the closure:** `nix why-depends /run/current-system nixpkgs#<pkg>`.
- **Unfree package refused:** add its package name to `andromeda.unfreePackages` in the module that enables it (or in `home/default.nix` for Home Manager packages).
- Do not "fix" by disabling checks or pinning random inputs; find the cause and report what was ruled out.
