{
  inputs,
  lib,
  osConfig,
  ...
}:
{
  imports = [ inputs.pi.homeModules.default ];

  config = lib.mkIf osConfig.andromeda.profiles.ai.enable {
    programs.pi.coding-agent.enable = true;

    home.file.".pi/agent/AGENTS.md".source = ../ai/context.md;
  };
}
