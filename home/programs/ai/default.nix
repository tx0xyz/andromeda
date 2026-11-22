# Codex package, global context and skills.
{ lib, pkgs, ... }:
let
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in
{
  programs.codex = {
    enable = true;
    package = pkgs.codex;
    context = ./context.md;
    inherit skills;
  };
}
