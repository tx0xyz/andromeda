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

  home.packages = with pkgs; [
    python3
    go
  ];
}
