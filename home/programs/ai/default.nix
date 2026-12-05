# AI coding agents (Antigravity CLI, Codex): packages, shared context and skills.
# Skills live in ./skills (one dir per skill, SKILL.md inside) and are wired
# to both agents from the same source; ./context.md is the shared global
# context (GEMINI.md for Antigravity CLI, AGENTS.md for Codex).
{
  lib,
  pkgs,
  ...
}:
let
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in
{
  programs.antigravity-cli = {
    enable = true;
    context.GEMINI = ./context.md;
    inherit skills;
  };
  programs.codex = {
    enable = true;
    package = pkgs.codex;
    mutableSettings = true;
    settings.sandbox_mode = "danger-full-access";
    context = ./context.md;
    inherit skills;
  };
}
