{pkgs, ...}: {
  programs = {
    vscode = {
      enable = true;
      package = pkgs.vscode.fhs;
    };
    uv.enable = true;
    bun = {
      enable = true;
      enableGitIntegration = false;
    };
  };

  home.packages = [pkgs.python3];
}
