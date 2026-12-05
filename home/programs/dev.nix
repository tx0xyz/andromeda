# General-purpose language runtimes and package managers.
{ pkgs, ... }:
{
  programs = {
    uv = {
      enable = true;
      settings = {
        python-preference = "managed";
        python-downloads = "automatic";
      };
    };
    bun = {
      enable = true;
      enableGitIntegration = false;
    };
  };

  home.packages = [ pkgs.python3 ];
}
