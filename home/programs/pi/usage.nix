{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  usage = pkgs.fetchzip {
    url = "https://registry.npmjs.org/@sreetej510/pi-usage/-/pi-usage-0.15.0.tgz";
    hash = "sha256-7Q0Q+ugoP1U9s4sqQF4xyprxwJ3Mo5zo6DMckdGtt0c=";
  };
in
lib.mkIf osConfig.andromeda.profiles.ai.enable {
  programs.pi.coding-agent.extensions = [ "${usage}/dist/index.js" ];
}
