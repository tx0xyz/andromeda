# System context (NixOS host `orion`)

The machine runs NixOS from the flake in `/etc/nixos` (git repo, branch `master`). Arch Linux shares the disk.

## Rules when changing the system configuration
- Declare everything in the flake; never install or configure things imperatively (`nix-env`, `nix profile`, editing files in `/etc`).
- A local Git commit is mandatory for every change you make in `/etc/nixos`, even if the user did not explicitly ask for one. Do not include unrelated changes. Use one Conventional Commit per logical change (`feat:`, `fix:`, `refactor:`, `docs:`). Never push.
- Run `nixos-rebuild dry-build --flake /etc/nixos#orion` before committing. If it fails or is blocked, report why the changes remain uncommitted. After committing, verify with `git status` and report the commit hashes.
- Never apply the configuration (`nh os switch`, `nixos-rebuild switch`, `boot`, `test`) unless the user explicitly asks.
- Read the relevant skill (`nix-*`) before installing programs or editing the config.
- Use a dedicated directory for a program with complex Nix configuration or separately configured plugins. Keep the program and its plugin modules together in that directory, not in sibling files at the top level.

## Pi permissions
- Do not work around a denied permission request. Report the denial to the user instead.

## Hard limits
- Never modify or delete the Arch subvolumes (`@arch/**`).
- Never modify the contents of `/vault` (`@vault`), `/etc/cryptsetup-keys.d` (`@cryptdata`) or `/var/lib/sbctl` (`@sbkeys`): they are shared with Arch and hold personal data and key material.
- Never run `wipefs`, `cryptsetup luksFormat`, or delete/reformat any partition, LV or btrfs subvolume without an explicit new request from the user.
- The second disk (`alphacrypt`, `/games`, `/external`) is out of scope.

## Language
Talk to the user in the language they use (Russian is typical); keep code, comments and commit messages in English.
