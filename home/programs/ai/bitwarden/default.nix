# Bitwarden Antigravity plugin (bitwarden/mcp-server + SKILL.md, disabled by default).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  ai = config.lib.andromedaAi;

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

  bitwardenMcpWrapper = ai.mkEnvMcpWrapper {
    name = "bitwarden-mcp-wrapper";
    package = bitwardenMcp;
    extraPackages = [ pkgs.bitwarden-cli ];
    secretName = "bitwarden";
    envFileVar = "BITWARDEN_ENV_FILE";
    extraScript = ''
      runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      session_file="''${BITWARDEN_SESSION_FILE:-$runtime_dir/bw-session}"
      if [[ -z "''${BW_SESSION:-}" && -r "$session_file" ]]; then
        IFS= read -r bw_session < "$session_file" || true
        if [[ -n "$bw_session" ]]; then
          export BW_SESSION="$bw_session"
        fi
      fi
    '';
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.file = ai.mkAntigravityPlugin {
    name = "bitwarden";
    displayName = "Bitwarden";
    description = "Search, read, and manage Bitwarden vault items and organization resources via the official Bitwarden MCP server.";
    command = lib.getExe bitwardenMcpWrapper;
    skillFile = ./SKILL.md;
    disabled = true;
    suggestedPrompts = [
      "Check my Bitwarden vault status"
      "Search Bitwarden for a login entry"
      "Generate a secure password with Bitwarden"
    ];
  };
}
