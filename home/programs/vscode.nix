{ pkgs, ... }:
{
  programs = {
    vscode.enable = true;
    uv.enable = true;
    bun = {
      enable = true;
      enableGitIntegration = false;
    };
  };

  home.packages = [ pkgs.python3 ];
}
