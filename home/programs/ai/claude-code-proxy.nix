{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  proxy = inputs.claude-code-proxy.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [ proxy ];

  systemd.user.services.claude-code-proxy = {
    Unit.Description = "Claude Code provider proxy";
    Service = {
      ExecStart = "${lib.getExe proxy} serve --no-monitor --port 18765";
      Environment = [
        "CCP_BIND_ADDRESS=127.0.0.1"
        "CCP_AUTO_REVIEW_MODEL=gpt-6-luna"
      ];
      Restart = "on-failure";
      RestartSec = "5s";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
