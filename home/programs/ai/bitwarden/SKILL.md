---
name: bitwarden
description: Search, read, generate, and manage Bitwarden vault items, folders, sends, and organization resources via the `bitwarden` MCP server. Use whenever the user asks to look up credentials, check vault status, generate passwords/TOTP codes, or manage Bitwarden items or organization settings.
---

# Bitwarden MCP Workflow

Use the `bitwarden` MCP server tools (backed by `@bitwarden/mcp-server` and `bw`) for local Bitwarden vault operations and optional Organization Public API administration.

## Authentication & Session Lifecycle

1. **Check status first:** Call the vault status tool before attempting reads or writes.
2. **Ephemeral session (`BW_SESSION`):**
   - The MCP wrapper reads `BW_SESSION` at startup from `$XDG_RUNTIME_DIR/bw-session` (stored in RAM/tmpfs).
   - If the vault is locked or unauthenticated, instruct the user to run `bw-unlock` in their Fish terminal (or `bw login` first if not logged in), then reload or toggle the Bitwarden plugin in Antigravity so the MCP process picks up the new session token.
   - Remind the user to run `bw-lock` in their terminal when finished so the vault is locked and `$XDG_RUNTIME_DIR/bw-session` is deleted.
3. **Optional static configuration:**
   - Self-hosted server URLs (`BW_API_BASE_URL`, `BW_IDENTITY_URL`) or Organization Public API credentials (`BW_CLIENT_ID`, `BW_CLIENT_SECRET`) can be placed in `/vault/secrets/bitwarden.env` (or `~/.config/bitwarden-mcp/env` when vault is disabled).
   - For self-hosted CLI logins, remind the user to configure the CLI server (`bw config server <url>`) if needed.

## Safety Guardrails

- **Protect secrets in output:** Never echo raw passwords, TOTP secrets, private keys, card security codes, or `BW_SESSION` tokens in responses unless the user explicitly asks to see them. Prefer confirming presence, usernames, URIs, or masked summaries first.
- **Confirm mutations:** Always ask the user for explicit confirmation before creating, editing, moving, restoring, or deleting vault items, folders, sends, or organization members/groups/policies.
- **Local-only:** Never suggest exposing this MCP server over a network or writing `BW_SESSION` into tracked files or persistent configs.
