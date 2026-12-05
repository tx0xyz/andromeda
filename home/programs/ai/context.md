# Global Agent Context

This machine runs NixOS declared in `/etc/nixos`. Never install or configure system packages imperatively (`nix-env`, `nix profile`, editing `/etc`); for system changes, work in `/etc/nixos` and follow its `AGENTS.md` and `.agents/skills/`.

## Shell, SSH, and session reliability

- Always pass non-interactive flags (`--yes`, `-y`, `CI=1`, `< /dev/null`) to scaffolders and installers so commands never hang waiting for stdin.
- Bound streaming monitoring commands explicitly (e.g., `zpool iostat 1 3`, `ping -c 4`); never leave unbounded monitors running.
- Run dev servers as daemons/background processes and clean them up when done.
- For Nix flakes in `/tmp` or directories without `.git`, initialize git or pass `path:.` to `nix develop` so Nix does not walk up to `/tmp`.
- SSH hosts and `UserKnownHostsFile = /vault/ssh/known_hosts` are configured in `~/.ssh/config`. Prefer `ssh <host>` directly; if overriding `-F`, pass `-o UserKnownHostsFile=/vault/ssh/known_hosts`.
- For broad research tasks (many web lookups or large directory audits), delegate batches to a research subagent instead of firing large parallel `search_web` bursts in the main thread.

## Pi permissions

- Do not work around a denied permission request. Report the denial to the user instead.

## Language

Talk to the user in the language they use (Russian is typical); keep code, comments and commit messages in English.
