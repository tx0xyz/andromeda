# Remnawave MCP server and shared MCP client registry (disabled by default).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  envFile =
    if vault.enable then
      "${vault.path}/secrets/remnawave.env"
    else
      "${config.xdg.configHome}/remnawave-mcp/env";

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

  remnawaveMcpWrapper = pkgs.writeShellApplication {
    name = "remnawave-mcp-wrapper";
    runtimeInputs = [ remnawaveMcp ];
    text = ''
      env_file="''${REMNAWAVE_ENV_FILE:-${envFile}}"
      if [[ -r "$env_file" ]]; then
        set -a
        # shellcheck disable=SC1090
        source "$env_file"
        set +a
      elif [[ -z "''${REMNAWAVE_BASE_URL:-}" || ( -z "''${REMNAWAVE_API_TOKEN_READ:-}" && -z "''${REMNAWAVE_API_TOKEN:-}" ) ]]; then
        printf 'remnawave-mcp: missing readable env file at %s (set REMNAWAVE_BASE_URL and REMNAWAVE_API_TOKEN_READ)\n' "$env_file" >&2
        exit 1
      fi
      exec remnawave-mcp "$@"
    '';
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  home.packages = [ remnawaveMcp ];

  programs.mcp = {
    enable = true;
    servers.remnawave = {
      command = lib.getExe remnawaveMcpWrapper;
      enabled = false;
    };
  };
}
