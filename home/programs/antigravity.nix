{ pkgs, ... }:
{
  programs.antigravity-cli.enable = true;

  programs.antigravity = {
    enable = true;
    package = pkgs.antigravity-ide.fhs;
  };
}
