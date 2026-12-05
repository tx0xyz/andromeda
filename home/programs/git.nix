{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "tx0";
        email = "echo@nyxiz.xyz";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;
      diff.algorithm = "histogram";
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
    };
  };
}
