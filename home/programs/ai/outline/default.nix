# Outline Wiki Antigravity plugin (mmmeff/outline-mcp-server + SKILL.md).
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
      "${vault.path}/secrets/outline.env"
    else
      "${config.xdg.configHome}/outline-mcp/env";

  outlineMcp = pkgs.buildNpmPackage {
    pname = "outline-mcp-server";
    version = "5.8.5";

    src = pkgs.fetchFromGitHub {
      owner = "mmmeff";
      repo = "outline-mcp-server";
      rev = "v5.8.5";
      hash = "sha256-KmWiz1YJwWjA1BNOEnm3LE916jchutciwyWU3e9xtco=";
    };

    npmDepsHash = "sha256-AENw8CFGou6p+l/n/oP0U6SthLazKv+Chik6I2QxA7Y=";

    meta = {
      description = "MCP server for the Outline knowledge base API";
      homepage = "https://github.com/mmmeff/outline-mcp-server";
      license = lib.licenses.mit;
      mainProgram = "outline-mcp-server-stdio";
    };
  };

  outlineMcpWrapper = pkgs.writeShellApplication {
    name = "outline-mcp-wrapper";
    runtimeInputs = [ outlineMcp ];
    text = ''
      env_file="''${OUTLINE_ENV_FILE:-${envFile}}"
      if [[ -r "$env_file" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
      elif [[ -z "''${OUTLINE_API_KEY:-}" ]]; then
        printf 'outline-mcp: missing readable env file at %s (set OUTLINE_API_KEY and OUTLINE_API_URL)\n' "$env_file" >&2
        exit 1
      fi
      exec outline-mcp-server-stdio "$@"
    '';
  };

  pluginManifest = jsonFormat.generate "outline-plugin.json" {
    name = "outline";
    displayName = "Outline Wiki";
    description = "Search, read, create, and organize documents and collections in your Outline knowledge base.";
    suggestedPrompts = [
      "Search Outline for onboarding or architecture docs"
      "List my Outline collections and recent documents"
      "Draft a new Outline document in a collection"
    ];
  };

  mcpConfig = jsonFormat.generate "outline-mcp-config.json" {
    mcpServers.outline = {
      command = lib.getExe outlineMcpWrapper;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.packages = [ outlineMcp ];

  home.file = {
    ".gemini/config/plugins/outline/plugin.json".source = pluginManifest;
    ".gemini/config/plugins/outline/mcp_config.json".source = mcpConfig;
    ".gemini/config/plugins/outline/skills/outline/SKILL.md".source = ./SKILL.md;
  };
}
