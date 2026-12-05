---
name: nix-search-options
description: Find NixOS and home-manager options and package attributes before writing a module. Use when you need to know whether an option, service or program module exists and what it takes.
---

- Packages: `nh search <term>` / `nix search nixpkgs <term>`.
- Evaluated NixOS option on this config: `nix eval /etc/nixos#nixosConfigurations.orion.config.<path>`; option definition/type: `nixos-option <path>` or `nix eval /etc/nixos#nixosConfigurations.orion.options.<path>.type.description`.
- home-manager options for user `nyxiz`: `nix eval --json "/etc/nixos#nixosConfigurations.orion.config.home-manager.users.nyxiz.programs" --apply builtins.attrNames`; module sources are in the home-manager input (`nix eval --raw --impure --expr '(builtins.getFlake "/etc/nixos").inputs.home-manager.outPath'`, then `modules/programs/<name>`).
- NixOS module sources: `nix eval --raw nixpkgs#path` + `/nixos/modules/`.
- Prefer a module option over a raw package or `extraConfig`; read the module source when option docs are unclear.
