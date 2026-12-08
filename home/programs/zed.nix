# Zed editor with declarative settings, auto-installed extensions, Stylix theme,
# native Vim mode, shared LSP binaries from nvf, remote SSH server, and ACP agents.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  nvfLsp = name: builtins.head config.programs.nvf.settings.vim.lsp.servers.${name}.cmd;
  remoteServerName = pkgs.zed-editor.remoteServerExecutableName;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.zed-editor = {
    enable = true;
    package = pkgs.zed-editor.fhs;
    mutableUserSettings = true;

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

      # Share exact LSP binaries managed by nvf (home/programs/nvf/languages.nix).
      lsp = {
        nil = {
          binary.path = nvfLsp "nil";
          initialization_options.formatting.command = [ (lib.getExe pkgs.nixfmt) ];
        };
        ruff.binary.path = nvfLsp "ruff";
        gopls.binary.path = nvfLsp "gopls";
        clangd.binary.path = nvfLsp "clangd";
        lua-language-server.binary.path = nvfLsp "lua-language-server";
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
