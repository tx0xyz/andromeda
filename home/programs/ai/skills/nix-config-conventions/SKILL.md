---
name: nix-config-conventions
description: Layout and conventions of the /etc/nixos flake (modules vs home, umport, programs layout). Read before adding or moving any config file.
---

```
flake.nix, parts/hosts.nix     # inputs, nixosConfigurations (passes `inputs`, `umport`)
hosts/orion/                   # machine-specific: hardware, storage, hostname, imports
modules/**.nix                 # system (NixOS) modules, auto-imported with umport
home/default.nix               # home-manager wiring; umports every other file in home/
home/vault.nix                 # links into /vault + xdg.userDirs
home/programs/<name>.nix       # simple, self-contained program configuration
home/programs/<name>/default.nix # main module for a complex program or one with separate plugin modules
home/programs/<name>/<plugin>.nix # plugin module next to its program's main module
```

- `umport` (github:yunfachi/nypkgs) imports EVERY `.nix` file under `modules/` and `home/` recursively. No aggregator `default.nix` files; a new file is picked up automatically. To disable something delete the file or add it to `exclude`.
- Give complex program configurations a dedicated directory. If a program has separately configured plugins, give it a dedicated directory even if its main module is small. Keep the main module, plugin modules, and related raw configuration together; do not add top-level `<program>-<plugin>.nix` files.
- A program's `default.nix` configures the program itself; it does not import sibling plugin modules because `umport` already discovers them.
- Raw config files inside a program directory must not end in `.nix`.
- System modules go in `modules/`, home-manager modules in `home/`; never mix them.
- Anything not configured through Nix is the exception. Currently only the Zen profile (`~/.config/zen` -> `/vault/AppData/ZenBrowser`).
- Personal data directories are symlinks into `/vault`, declared in `home/vault.nix` via `mkOutOfStoreSymlink`.
- New files must be `git add`ed before building (flakes ignore untracked files).
- Format with `nixfmt`; comments in English.
