# AI coding agents (Claude Code, Codex): packages, shared context and skills.
# Skills live in ./skills (one dir per skill, SKILL.md inside) and are wired
# to both agents from the same source; ./context.md is the shared global
# context (CLAUDE.md for Claude Code, AGENTS.md for Codex).
{ lib, pkgs, ... }:
let
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;
    context = ./context.md;
    inherit skills;
    settings = {
      # Keep what was already set by hand in ~/.claude/settings.json.
      theme = "auto";
      agentPushNotifEnabled = true;
      tui = "fullscreen";
      permissions = {
        allow = [
          "Bash(nh os build:*)"
          "Bash(nh search:*)"
          "Bash(nix search:*)"
          "Bash(nix eval:*)"
          "Bash(nix flake check:*)"
          "Bash(nix flake show:*)"
          "Bash(nix flake metadata:*)"
          "Bash(nixos-rebuild dry-build:*)"
          "Bash(nixos-option:*)"
          "Bash(nixfmt:*)"
          "Bash(git status:*)"
          "Bash(git diff:*)"
          "Bash(git log:*)"
          "Bash(git add:*)"
          "Bash(git commit:*)"
          "Read(/etc/nixos/**)"
        ];
        deny = [
          "Bash(wipefs:*)"
          "Bash(cryptsetup luksFormat:*)"
        ];
      };
    };
  };

  programs.codex = {
    enable = true;
    package = pkgs.codex;
    context = ./context.md;
    inherit skills;
  };
}
