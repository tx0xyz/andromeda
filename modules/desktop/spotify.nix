# Spotify desktop client, run inside Firejail with a filtered session D-Bus.
# Port 57621 is used for local-network track sync; mDNS for Spotify Connect is
# covered by Avahi.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (config.andromeda.profiles.desktop.enable && pkgs.stdenv.hostPlatform.isx86_64) {
  andromeda.unfreePackages = [ "spotify" ];
  networking.firewall.allowedTCPPorts = [ 57621 ];

  andromeda.firejail.apps.spotify = {
    package = pkgs.spotify;
    baseProfile = "spotify.profile";
    # Nix binaries live in /nix/store, outside what private-bin/private-etc
    # expect; keeping them breaks the wrapper, fonts and the audio config.
    postLines = ''
      ignore private-bin
      ignore private-etc
    '';
    dbusOwn = [ "org.mpris.MediaPlayer2.spotify" ];
    extraDbusTalk = [ "org.mpris.MediaPlayer2.Player" ];
    binaries.spotify = {
      executable = "${lib.getBin pkgs.spotify}/bin/spotify";
      desktop = "${pkgs.spotify}/share/applications/spotify.desktop";
    };
  };
}
