{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting

      # `kitten ssh` copies terminfo/shell integration; fall back to plain ssh.
      if test -z "$SSH_CONNECTION"; and test "$TERM" = xterm-kitty
        function ssh
          kitten ssh $argv
          if test $status = 1
            command ssh $argv
          end
        end
      end
    '';
    shellAliases.cdt = "cd (mktemp --directory --tmpdir cdt.XXXXXXXX)";
    shellInit = ''
      set -gx GOPATH "$HOME/.cache/go"
    '';
  };
}
