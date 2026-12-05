# Google Chrome web browser, run inside Firejail with a filtered session D-Bus:
# it may own its MPRIS name (media keys, DMS player widget), talk to
# notifications, the secret service, screen-saver inhibition, the tray and
# desktop portals, and nothing else on the bus.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  profile = pkgs.writeText "google-chrome.profile" ''
    # ChatGPT Chrome integration: allow Chrome to execute the native messaging
    # host (com.openai.codexextension) installed by ChatGPT under ~/.codex or
    # ~/.cache/chatgpt while keeping both directories read-only to Chrome.
    ignore private-cache
    ignore noexec ''${HOME}

    noblacklist ''${HOME}/.codex/plugins/cache
    noblacklist ''${HOME}/.cache/chatgpt
    mkdir ''${HOME}/.codex/plugins/cache
    mkdir ''${HOME}/.cache/chatgpt
    whitelist ''${HOME}/.codex/plugins/cache
    whitelist ''${HOME}/.cache/chatgpt
    read-only ''${HOME}/.codex/plugins/cache
    read-only ''${HOME}/.cache/chatgpt

    include ${pkgs.firejail}/etc/firejail/google-chrome.profile

    # Native Wayland (Ozone) via the nixpkgs wrapper's NIXOS_OZONE_WL hook.
    env NIXOS_OZONE_WL=1

    # Session bus: filtered to prevent sandbox escapes (e.g. systemd --user).
    dbus-user filter
    dbus-user.own org.mpris.MediaPlayer2.chromium.*
    dbus-user.talk org.freedesktop.Notifications
    dbus-user.talk org.freedesktop.ScreenSaver
    dbus-user.talk org.freedesktop.secrets
    dbus-user.talk org.kde.StatusNotifierWatcher
    dbus-user.talk org.freedesktop.portal.*
    # No system bus.
    dbus-system none
  '';
  chromeExe = "${lib.getBin pkgs.google-chrome}/bin/google-chrome-stable";
in
lib.mkIf config.andromeda.profiles.desktop.enable {
  andromeda.unfreePackages = [ "google-chrome" ];
  environment.systemPackages = [ pkgs.google-chrome ];

  programs.firejail = {
    enable = true;
    wrappedBinaries = {
      google-chrome-stable = {
        executable = chromeExe;
        desktop = "${pkgs.google-chrome}/share/applications/google-chrome.desktop";
        inherit profile;
      };
      google-chrome = {
        executable = chromeExe;
        desktop = "${pkgs.google-chrome}/share/applications/com.google.Chrome.desktop";
        inherit profile;
      };
    };
  };
}
