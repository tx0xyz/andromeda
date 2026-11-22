{ pkgs, ... }:
{
  # The upstream pi-sandbox broker requests this absolute shell path.
  systemd.tmpfiles.rules = [ "L /bin/bash - - - - ${pkgs.bash}/bin/bash" ];
}
