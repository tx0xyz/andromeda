# Bitwarden Antigravity plugin (bitwarden/mcp-server + SKILL.md, disabled by default).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  jsonFormat = pkgs.formats.json { };

  envFile =
    if vault.enable then
      "${vault.path}/secrets/bitwarden.env"
    else
      "${config.xdg.configHome}/bitwarden-mcp/env";

  bitwardenMcp = pkgs.buildNpmPackage {
    pname = "bitwarden-mcp-server";
    version = "2026.7.0";

    src = pkgs.fetchFromGitHub {
      owner = "bitwarden";
      repo = "mcp-server";
      rev = "v2026.7.0";
      hash = "sha256-IYXRpqcJBPE9iZFZeTqZGhJUgUjgO8Di93IapXmDmFo=";
    };

    npmDepsHash = "sha256-rCK8vaZdsyOLgWRub54exa8TTgB7NeXjDnhlz5DBTOY=";
    npmFlags = [ "--ignore-scripts" ];

    meta = {
      description = "Official MCP server for Bitwarden vault management and organization administration";
      homepage = "https://github.com/bitwarden/mcp-server";
      license = lib.licenses.gpl3Only;
      mainProgram = "mcp-server-bitwarden";
    };
  };

  bitwardenMcpWrapper = pkgs.writeShellApplication {
    name = "bitwarden-mcp-wrapper";
    runtimeInputs = [
      bitwardenMcp
      pkgs.bitwarden-cli
    ];
    text = ''
      env_file="''${BITWARDEN_ENV_FILE:-${envFile}}"
      if [[ -r "$env_file" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
      fi

      runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      session_file="''${BITWARDEN_SESSION_FILE:-$runtime_dir/bw-session}"
      if [[ -z "''${BW_SESSION:-}" && -r "$session_file" ]]; then
        IFS= read -r bw_session < "$session_file" || true
        if [[ -n "$bw_session" ]]; then
          export BW_SESSION="$bw_session"
        fi
      fi

      exec mcp-server-bitwarden "$@"
    '';
  };

  pluginManifest = jsonFormat.generate "bitwarden-plugin.json" {
    name = "bitwarden";
    displayName = "Bitwarden";
    description = "Search, read, and manage Bitwarden vault items and organization resources via the official Bitwarden MCP server.";
    disabled = true;
    suggestedPrompts = [
      "Check my Bitwarden vault status"
      "Search Bitwarden for a login entry"
      "Generate a secure password with Bitwarden"
    ];
  };

  mcpConfig = jsonFormat.generate "bitwarden-mcp-config.json" {
    mcpServers.bitwarden = {
      command = lib.getExe bitwardenMcpWrapper;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.packages = [ bitwardenMcp ];

  home.file = {
    ".gemini/config/plugins/bitwarden/plugin.json".source = pluginManifest;
    ".gemini/config/plugins/bitwarden/mcp_config.json".source = mcpConfig;
    ".gemini/config/plugins/bitwarden/skills/bitwarden/SKILL.md".source = ./SKILL.md;
  };
}
