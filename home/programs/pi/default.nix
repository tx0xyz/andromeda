{ inputs, lib, ... }:
let
  skillDir = ../ai/skills;
  skills = lib.filterAttrs (_: type: type == "directory") (builtins.readDir skillDir);
in
{
  imports = [ inputs.pi.homeModules.default ];
  programs.pi.coding-agent.enable = true;

  home.file = lib.mapAttrs' (
    name: _: lib.nameValuePair ".pi/agent/skills/${name}" { source = skillDir + "/${name}"; }
  ) skills // {
    ".pi/agent/AGENTS.md".source = ../ai/context.md;

    ".pi/agent/extensions/pi-permission-system/config.json".text = builtins.toJSON {
      authorizerChain = [ "auto-review" ];
      permission = {
        bash."*" = "ask";
        external_directory = "ask";
      };
    };
  };
}
