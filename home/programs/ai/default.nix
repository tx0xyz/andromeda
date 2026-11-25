# AI coding agents (Claude Code, Codex): packages, shared context and skills.
# Skills live in ./skills (one dir per skill, SKILL.md inside) and are wired
# to both agents from the same source; ./context.md is the shared global
# context (CLAUDE.md for Claude Code, AGENTS.md for Codex).
{
  lib,
  pkgs,
  ...
}: let
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (builtins.readDir ./skills);
in {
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
      effortLevel = "medium";
      env = {
        ANTHROPIC_BASE_URL = "http://127.0.0.1:18765";
        ANTHROPIC_AUTH_TOKEN = "unused";
        ANTHROPIC_MODEL = "gpt-6.2-sol[1m]";
        ANTHROPIC_SMALL_FAST_MODEL = "gpt-6.2-luna[1m]";
        CLAUDE_CODE_AUTO_MODE_SERVER = "0";
        CLAUDE_CODE_AUTO_MODE_MODEL = "gpt-6.2-luna";
        CLAUDE_CODE_AUTO_COMPACT_WINDOW = "272000";
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
        CLAUDE_CODE_DISABLE_NONSTREAMING_FALLBACK = "1";
      };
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
        ask = [
          "Bash(wipefs:*)"
          "Bash(cryptsetup luksFormat:*)"
        ];
      };
    };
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
