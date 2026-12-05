# Visual Studio Code with declarative settings, nixpkgs extensions, Stylix theme,
# and embedded Neovim (nvf) integration via vscode-neovim.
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
        "google.antigravity.sandbox.enabled" = false;
        "google.antigravity.terminal.sandbox" = false;
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nixd";
        "nix.formatterPath" = "nixfmt";
        "editor.fontLigatures" = true;
        "terminal.integrated.defaultProfile.linux" = "fish";
        "telemetry.telemetryLevel" = "off";
      };
    };
  };
}
