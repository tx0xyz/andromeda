{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  subagents = pkgs.fetchzip {
    url = "https://registry.npmjs.org/@gotgenes/pi-subagents/-/pi-subagents-25.0.5.tgz";
    hash = "sha256-UhB8Lp7vE2PC7UCOvHkypPyWT0BdV70zLj3jR/r/hJo=";
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.pi.coding-agent.extensions = [ "${subagents}/src/index.ts" ];
}
