{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.vscode = {
    enable = true;
    package = pkgs.vscode.fhs;
  };
}
