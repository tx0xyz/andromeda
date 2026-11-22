# AI coding agent packages and Codex context and skills.
{ lib, pkgs, ... }:
let
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in
{
  home.packages = [ pkgs.claude-code ];

  programs.codex = {
    enable = true;
    package = pkgs.codex;
    context = ./context.md;
    inherit skills;
  };
}
