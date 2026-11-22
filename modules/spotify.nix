# Spotify desktop client (it was a Flatpak on Arch), run inside Firejail with a
# filtered session D-Bus: it may own its MPRIS name (media keys, DMS player
# widget), talk to notifications, the secret service, the tray and the portals,
# and nothing else on the bus. Port 57621 is used for local-network track sync;
# mDNS for Spotify Connect is covered by Avahi.
{ lib, pkgs, ... }:
let
  # The stock profile plus the adjustments the Nix store layout needs.
  profile = pkgs.writeText "spotify.profile" ''
    include ${pkgs.firejail}/etc/firejail/spotify.profile

    # Nix binaries live in /nix/store, outside what private-bin/private-etc
    # expect; keeping them breaks the wrapper, fonts and the audio config.
    ignore private-bin
    ignore private-etc

    # Session bus: filtered (see dbus-user.own/talk in the stock profile).
    dbus-user filter
    dbus-user.own org.mpris.MediaPlayer2.spotify
    dbus-user.talk org.freedesktop.Notifications
    dbus-user.talk org.freedesktop.secrets
    dbus-user.talk org.mpris.MediaPlayer2.Player
    dbus-user.talk org.kde.StatusNotifierWatcher
    dbus-user.talk org.freedesktop.portal.*
    # No system bus.
    dbus-system none
  '';
  # Native Wayland (Ozone) instead of XWayland: the package drops DISPLAY when
  # NIXOS_OZONE_WL=1, and CEF needs the Ozone flags.
  spotify-wayland = pkgs.writeShellScript "spotify-wayland" ''
    export NIXOS_OZONE_WL=1
    exec ${lib.getBin pkgs.spotify}/bin/spotify \
      --enable-features=UseOzonePlatform,WaylandWindowDecorations \
      --ozone-platform=wayland "$@"
  '';
in
{
  environment.systemPackages = [ pkgs.spotify ];
  networking.firewall.allowedTCPPorts = [ 57621 ];

  programs.firejail = {
    enable = true;
    wrappedBinaries.spotify = {
      executable = spotify-wayland;
      desktop = "${pkgs.spotify}/share/applications/spotify.desktop";
      inherit profile;
    };
  };
}
