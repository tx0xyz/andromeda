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
home/programs/<name>.nix       # program configurable through Nix
home/programs/<name>/default.nix + raw files   # program NOT configurable through Nix
```

- `umport` (github:yunfachi/nypkgs) imports EVERY `.nix` file under `modules/` and `home/` recursively. No aggregator `default.nix` files; a new file is picked up automatically. To disable something delete the file or add it to `exclude`.
- Raw config files inside a program directory must not end in `.nix`.
- System modules go in `modules/`, home-manager modules in `home/`; never mix them.
- Anything not configured through Nix is the exception. Currently only the Zen profile (`~/.config/zen` -> `/vault/AppData/ZenBrowser`).
- Personal data directories are symlinks into `/vault`, declared in `home/vault.nix` via `mkOutOfStoreSymlink`.
- New files must be `git add`ed before building (flakes ignore untracked files).
- Format with `nixfmt`; comments in English.
