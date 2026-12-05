{ inputs, ... }:
{
  imports = [ inputs.pi.homeModules.default ];
  programs.pi.coding-agent.enable = true;

  home.file.".pi/agent/AGENTS.md".source = ../ai/context.md;
}
