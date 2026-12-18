# Remnawave MCP server and shared MCP client registry (disabled by default).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  ai = config.lib.andromedaAi;

  remnawaveMcp = pkgs.buildNpmPackage {
    pname = "remnawave-mcp";
    version = "0.1.2";

    src = pkgs.fetchFromGitHub {
      owner = "folexz";
      repo = "remnawave-mcp";
      rev = "d47909c58a202b3f2fe94bc81accaf9753ff2808";
      hash = "sha256-FIoTuTcz/P4Vj+7FSEb0D3lktJHDipo6oBMpt+4FVAc=";
    };

    npmDepsHash = "sha256-oL7LRFzgWZw5CTX0PFGrBzeCOPUB7+X5Yk6viHcbUmE=";

    meta = {
      description = "MCP server for the Remnawave panel API";
      homepage = "https://github.com/folexz/remnawave-mcp";
      license = lib.licenses.mit;
      mainProgram = "remnawave-mcp";
    };
  };

  remnawaveMcpWrapper = ai.mkEnvMcpWrapper {
    name = "remnawave-mcp-wrapper";
    package = remnawaveMcp;
    secretName = "remnawave";
    envFileVar = "REMNAWAVE_ENV_FILE";
    requiredVars = [ "REMNAWAVE_BASE_URL" ];
    requiredAnyVars = [
      "REMNAWAVE_API_TOKEN_READ"
      "REMNAWAVE_API_TOKEN"
    ];
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.mcp = {
    enable = true;
    servers.remnawave = {
      command = lib.getExe remnawaveMcpWrapper;
      enabled = false;
    };
  };
}
