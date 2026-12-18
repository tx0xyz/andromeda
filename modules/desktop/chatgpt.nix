# ChatGPT desktop app, run inside Firejail with a filtered session D-Bus and
# Google Chrome integration (shared /tmp IPC socket, NativeMessagingHosts
# manifest access, and a system-wide native messaging host fallback).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  extensionHost = "${pkgs.chatgpt}/lib/chatgpt/resources/plugins/openai-bundled/plugins/chrome/extension-host/linux/x64/extension-host";

  nativeMessagingManifest = builtins.toJSON {
    name = "com.openai.codexextension";
    description = "ChatGPT browser native messaging host";
    path = extensionHost;
    type = "stdio";
    allowed_origins = [
      "chrome-extension://hehggadaopoacecdllhhajmbjkdcmajg/"
      "chrome-extension://odlomjlbamekndcpllcnffbgeohgkmjh/"
    ];
  };
in
lib.mkIf
  (
    config.andromeda.profiles.desktop.enable
    && config.andromeda.profiles.ai.enable
    && pkgs.stdenv.hostPlatform.isx86_64
  )
  {
    andromeda.unfreePackages = [
      "chatgpt"
      "chatgpt-primary-runtime"
    ];

    # System-wide fallback manifest pointing straight at the Nix store binary so
    # Chrome can connect even before ChatGPT writes its per-user manifest.
    environment.etc."opt/chrome/native-messaging-hosts/com.openai.codexextension.json".text =
      nativeMessagingManifest;

    andromeda.firejail.apps.chatgpt = {
      package = pkgs.chatgpt;
      baseProfile = "electron-common.profile";
      preLines = ''
        # Share /tmp with Google Chrome for /tmp/codex-browser-use and
        # /tmp/codex-tab-context-assets IPC.
        ignore private-tmp

        # Persist ~/.cache/chatgpt/bundled-plugins-v2 across runs and keep it
        # visible to Chrome if the native messaging manifest references it.
        ignore private-cache

        # ChatGPT executes bundled plugin binaries from ~/.cache/chatgpt and ~/.codex.
        ignore noexec ''${HOME}

        # Override electron-common's `dbus-user none` so we can filter the session bus.
        ignore dbus-user none

        # ChatGPT / Codex state, Electron userData (~/.config/Codex), and plugin cache.
        noblacklist ''${HOME}/.config/Codex
        noblacklist ''${HOME}/.config/ChatGPT
        noblacklist ''${HOME}/.cache/chatgpt
        noblacklist ''${HOME}/.codex

        mkdir ''${HOME}/.config/Codex
        mkdir ''${HOME}/.config/ChatGPT
        mkdir ''${HOME}/.cache/chatgpt
        mkdir ''${HOME}/.codex

        whitelist ''${HOME}/.config/Codex
        whitelist ''${HOME}/.config/ChatGPT
        whitelist ''${HOME}/.cache/chatgpt
        whitelist ''${HOME}/.codex

        # Chrome integration: check Chrome extension status and write the native
        # messaging host manifest under ~/.config/google-chrome/NativeMessagingHosts.
        noblacklist ''${HOME}/.config/google-chrome/NativeMessagingHosts
        mkdir ''${HOME}/.config/google-chrome/NativeMessagingHosts
        whitelist ''${HOME}/.config/google-chrome/NativeMessagingHosts
      '';
      extraDbusTalk = [
        "org.freedesktop.ScreenSaver"
        "org.freedesktop.secrets"
      ];
      binaries.chatgpt = {
        executable = "${lib.getBin pkgs.chatgpt}/bin/chatgpt";
        desktop = "${pkgs.chatgpt}/share/applications/chatgpt.desktop";
      };
    };
  }
