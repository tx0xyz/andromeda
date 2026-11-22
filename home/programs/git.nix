{
  programs.git = {
    enable = true;
    settings.user = {
      name = "tx0";
      email = "echo@nyxiz.xyz";
    };
    ignores = [ "**/.claude/settings.local.json" ];
  };
}
