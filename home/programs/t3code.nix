# T3 Code: GUI control plane for local coding agents (Codex, Antigravity ACP).
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf (osConfig.andromeda.profiles.ai.enable && osConfig.andromeda.profiles.desktop.enable) {
  home.packages = [ pkgs.antigravity-acp ];

  programs.t3code = {
    enable = true;
    package = pkgs.t3code.override {
      enableCodex = true;
    };
    mutableUserSettings = true;
    userSettings = {
      providerInstances = {
        codex = {
          driver = "codex";
          enabled = true;
          config = {
            enabled = true;
            binaryPath = "codex";
          };
        };
        antigravity = {
          driver = "antigravity";
          enabled = true;
          config = {
            enabled = true;
            binaryPath = lib.getExe pkgs.antigravity-acp;
          };
        };
      };
    };
  };
}
