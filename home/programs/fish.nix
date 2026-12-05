{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting

      # `kitten ssh` copies terminfo/shell integration; use `command ssh` to bypass.
      if test -z "$SSH_CONNECTION"; and test "$TERM" = xterm-kitty
        function ssh --wraps ssh
          kitten ssh $argv
        end
      end
    '';
    shellAliases.cdt = "cd (mktemp --directory --tmpdir cdt.XXXXXXXX)";
    shellInit = ''
      set -gx GOPATH "$HOME/.cache/go"
    '';
  };
}
