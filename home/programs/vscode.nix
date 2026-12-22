# Visual Studio Code with declarative settings, nixpkgs extensions, Stylix theme,
# embedded Neovim (nvf) integration via vscode-neovim, and Nix-managed language tools.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.vscode = {
    enable = true;
    package = pkgs.vscode.fhs;
    mutableExtensionsDir = true;

    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;

      extensions = with pkgs.vscode-extensions; [
        asvetliakov.vscode-neovim
        jnoortheen.nix-ide
        ms-python.python
        ms-python.debugpy
        ms-python.vscode-pylance
        charliermarsh.ruff
        ms-toolsai.jupyter
        golang.go
        redhat.java
        vscjava.vscode-java-pack
        vscjava.vscode-gradle
        vscjava.vscode-maven
        ms-vscode.cmake-tools
        ms-vscode.makefile-tools
        ms-vscode-remote.remote-ssh
        ms-vscode-remote.remote-containers
        bradlc.vscode-tailwindcss
        vue.volar
        svelte.svelte-vscode
        github.vscode-github-actions
        mechatroner.rainbow-csv
      ];

      userSettings = {
        "vscode-neovim.neovimExecutablePaths.linux" = lib.getExe config.programs.nvf.finalPackage;
        "extensions.experimental.affinity" = {
          "asvetliakov.vscode-neovim" = 1;
        };

        # Nix-managed language servers, formatters, debuggers, and linters.
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = lib.getExe pkgs.nil;
        "nix.formatterPath" = lib.getExe pkgs.nixfmt;
        "ruff.path" = [ (lib.getExe pkgs.ruff) ];
        "clangd.path" = lib.getExe' pkgs.clang-tools "clangd";

        "go.useLanguageServer" = true;
        "go.toolsManagement.autoUpdate" = false;
        "go.toolsManagement.checkForUpdates" = "off";
        "go.lintTool" = "golangci-lint";
        "go.alternateTools" = {
          go = lib.getExe pkgs.go;
          gopls = lib.getExe pkgs.gopls;
          dlv = lib.getExe pkgs.delve;
          staticcheck = lib.getExe' pkgs.go-tools "staticcheck";
          golangci-lint = lib.getExe pkgs.golangci-lint;
          gotests = lib.getExe pkgs.gotests;
          gomodifytags = lib.getExe pkgs.gomodifytags;
          impl = lib.getExe pkgs.impl;
        };

        # Override Stylix's 18.67px default (14pt * 96/72) to a tighter editor font size.
        "editor.fontSize" = lib.mkForce 15;
        "terminal.integrated.fontSize" = lib.mkForce 14;
        "editor.fontLigatures" = true;
        "terminal.integrated.defaultProfile.linux" = "fish";
        "telemetry.telemetryLevel" = "off";
      }
      // lib.optionalAttrs osConfig.andromeda.profiles.ai.enable {
        "google.antigravity.sandbox.enabled" = false;
        "google.antigravity.terminal.sandbox" = false;
      };
    };
  };
}
