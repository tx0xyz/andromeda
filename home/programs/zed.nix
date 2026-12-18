# Zed editor with declarative settings, auto-installed extensions, Stylix theme,
# native Vim mode, Nix-managed LSP binaries, remote SSH server, and ACP agents.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  remoteServerName = pkgs.zed-editor.remoteServerExecutableName;

  # Expose NixOS's CA bundle via SSL_CERT_FILE so upstream binaries launched by Zed
  # (e.g. Registry ACP agents like antigravity-acp with embedded OpenSSL) verify TLS.
  zedPackage = pkgs.symlinkJoin {
    name = "zed-editor-fhs-${pkgs.zed-editor.version}";
    paths = [ pkgs.zed-editor.fhs ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/zeditor \
        --set-default SSL_CERT_FILE /etc/ssl/certs/ca-bundle.crt
    '';
    meta = pkgs.zed-editor.fhs.meta;
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.zed-editor = {
    enable = true;
    package = zedPackage;

    extraPackages = with pkgs; [
      nil
      nixfmt
      ruff
      gopls
      clang-tools
      lua-language-server
    ];

    extensions = [
      "nix"
      "java"
      "groovy"
      "neocmake"
      "make"
      "vue"
      "svelte"
      "github-actions"
      "rainbow-csv"
      "lua"
    ];

    userSettings = {
      vim_mode = true;
      relative_line_numbers = "enabled";
      auto_update = false;

      # Override Stylix's 18.67px default (14pt * 96/72) to a tighter editor font size.
      buffer_font_size = lib.mkForce 15;
      buffer_font_features.calt = true;

      terminal = {
        font_size = 14;
        shell.program = "fish";
      };

      telemetry = {
        diagnostics = false;
        metrics = false;
      };

      languages.Nix = {
        language_servers = [
          "nil"
          "!nixd"
        ];
        formatter.external = {
          command = lib.getExe pkgs.nixfmt;
        };
      };
    }
    // lib.optionalAttrs osConfig.andromeda.profiles.ai.enable {
      agent_servers = {
        Antigravity = {
          type = "custom";
          command = lib.getExe pkgs.antigravity-acp;
          args = [ ];
        };
        Codex = {
          type = "custom";
          command = lib.getExe pkgs.codex-acp;
          args = [ ];
        };
      };
    };
  };

  # pkgs.zed-editor.fhs does not expose `remote_server` in passthru, so Home Manager's
  # `programs.zed-editor.installRemoteServer` would silently skip it; link it directly.
  home.file.".zed_server/${remoteServerName}".source =
    lib.getExe' pkgs.zed-editor.remote_server remoteServerName;

  programs.fish.shellAliases.zed = "zeditor";
}
