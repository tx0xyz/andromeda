# AI coding agents (Antigravity CLI, Codex): packages and shared global context.
# ./context.md is wired as the global context (GEMINI.md for Antigravity CLI,
# AGENTS.md for Codex). NixOS repo rules and skills live in /etc/nixos/AGENTS.md
# and /etc/nixos/.agents/skills/.
{ pkgs, ... }:
{
  programs.antigravity-cli = {
    enable = true;
    context.GEMINI = ./context.md;
  };
  programs.codex = {
    enable = true;
    package = pkgs.codex;
    mutableSettings = true;
    settings.sandbox_mode = "danger-full-access";
    context = ./context.md;
  };
}
