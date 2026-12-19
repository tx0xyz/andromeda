# Bitwarden CLI, RAM-backed session helpers, and Bitwarden desktop SSH agent.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  sshAuthSock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";
in
lib.mkMerge [
  {
    home.packages = [ pkgs.bitwarden-cli ];

    programs.fish.functions = {
      bw-unlock = {
        description = "Unlock Bitwarden vault and store BW_SESSION in XDG_RUNTIME_DIR";
        body = ''
          set -l runtime_dir "$XDG_RUNTIME_DIR"
          if test -z "$runtime_dir"
            set runtime_dir "/run/user/"(id -u)
          end
          set -l session_file "$runtime_dir/bw-session"

          set -l session (command bw unlock --raw)
          or return $status

          if test -z "$session"
            echo "bw-unlock: failed to obtain session key" >&2
            return 1
          end

          sh -c 'umask 077 && printf "%s\n" "$1" > "$2"' _ "$session" "$session_file"
          or return $status

          set -gx BW_SESSION "$session"
          echo "Bitwarden unlocked (session saved to $session_file)"
        '';
      };

      bw-lock = {
        description = "Lock Bitwarden vault and remove ephemeral BW_SESSION file";
        body = ''
          set -l runtime_dir "$XDG_RUNTIME_DIR"
          if test -z "$runtime_dir"
            set runtime_dir "/run/user/"(id -u)
          end
          rm -f "$runtime_dir/bw-session"
          set -e BW_SESSION
          command bw lock
        '';
      };
    };
  }

  (lib.mkIf osConfig.andromeda.profiles.desktop.enable {
    # bitwarden-desktop itself is installed in modules/desktop/bitwarden.nix so
    # polkitd picks up its bundled com.bitwarden.Bitwarden.policy for biometrics.

    # Use Bitwarden's agent instead of the GNOME one (disabled in modules/).
    # environment.d does not expand systemd %h specifiers, so use the resolved path.
    # In shell sessions, preserve any existing SSH_AUTH_SOCK (e.g. forwarded over SSH).
    systemd.user.sessionVariables.SSH_AUTH_SOCK = sshAuthSock;
    home.sessionVariables.SSH_AUTH_SOCK = "\${SSH_AUTH_SOCK:-${sshAuthSock}}";
  })
]
