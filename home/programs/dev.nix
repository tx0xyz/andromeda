# General-purpose language runtimes and package managers.
{ pkgs, ... }:
{
  programs = {
    uv.enable = true;
    bun = {
      enable = true;
      enableGitIntegration = false;
    };
  };

  home.packages = [ pkgs.python3 ];
}
