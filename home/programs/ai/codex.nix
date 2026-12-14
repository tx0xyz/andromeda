# OpenAI Codex CLI.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.codex = {
    enable = true;
    package = pkgs.codex;
    mutableSettings = true;
    enableMcpIntegration = true;
    settings.sandbox_mode = "danger-full-access";
  };
}
