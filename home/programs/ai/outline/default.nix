# Outline Wiki Antigravity plugin (mmmeff/outline-mcp-server + SKILL.md).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  ai = config.lib.andromedaAi;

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

  outlineMcpWrapper = ai.mkEnvMcpWrapper {
    name = "outline-mcp-wrapper";
    package = outlineMcp;
    secretName = "outline";
    envFileVar = "OUTLINE_ENV_FILE";
    requiredVars = [
      "OUTLINE_API_KEY"
      "OUTLINE_API_URL"
    ];
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.file = ai.mkAntigravityPlugin {
    name = "outline";
    displayName = "Outline Wiki";
    description = "Search, read, create, and organize documents and collections in your Outline knowledge base.";
    command = lib.getExe outlineMcpWrapper;
    skillFile = ./SKILL.md;
    suggestedPrompts = [
      "Search Outline for onboarding or architecture docs"
      "List my Outline collections and recent documents"
      "Draft a new Outline document in a collection"
    ];
  };
}
