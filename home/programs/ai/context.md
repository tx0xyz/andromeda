# System context (NixOS host `orion`)

The machine runs NixOS from the flake in `/etc/nixos` (git repo, branch
`master`).

## Rules when changing the system configuration

- Declare everything in the flake; never install or configure things
  imperatively (`nix-env`, `nix profile`, editing files in `/etc`).
- A local Git commit is mandatory for every change you make in `/etc/nixos`,
  even if the user did not explicitly ask for one. Do not include unrelated
  changes. Use one Conventional Commit per logical change (`feat:`, `fix:`,
  `refactor:`, `docs:`). Never push.
- Run `nixos-rebuild dry-build --flake /etc/nixos#orion` before committing. If
  it fails or is blocked, report why the changes remain uncommitted. After
  committing, verify with `git status` and report the commit hashes.
- Never apply the configuration (`nh os switch`, `nixos-rebuild switch`, `boot`,
  `test`) unless the user explicitly asks.
- Read the relevant skill (`nix-*`) before installing programs or editing the
  config.
- Use a dedicated directory for a program with complex Nix configuration or
  separately configured plugins. Keep the program and its plugin modules
  together in that directory, not in sibling files at the top level.
- Run `nixfmt`, `git add`, `nixos-rebuild dry-build`, and `git commit` as
  separate simple commands (do not chain them with `&&` or `$(...)`) so
  prefix-based permission rules match cleanly.

## Shell, SSH, and session reliability

- Always pass non-interactive flags (`--yes`, `-y`, `CI=1`, `< /dev/null`) to
  scaffolders and installers so commands never hang waiting for stdin.
- Bound streaming monitoring commands explicitly (e.g., `zpool iostat 1 3`,
  `ping -c 4`); never leave unbounded monitors running.
- Run dev servers as daemons/background processes and clean them up when done.
- For Nix flakes in `/tmp` or directories without `.git`, initialize git or pass
  `path:.` to `nix develop` so Nix does not walk up to `/tmp`.
- SSH hosts and `UserKnownHostsFile = /vault/ssh/known_hosts` are configured in
  `home/programs/ssh.nix`. Prefer `ssh <host>` directly; if overriding `-F`,
  pass `-o UserKnownHostsFile=/vault/ssh/known_hosts`.
- For broad research tasks (many web lookups or large directory audits),
  delegate batches to a research subagent instead of firing large parallel
  `search_web` bursts in the main thread.

## Pi permissions

- Do not work around a denied permission request. Report the denial to the user
  instead.

## Language

Talk to the user in the language they use (Russian is typical); keep code,
comments and commit messages in English.
