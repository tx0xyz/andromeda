# home-manager, wired into every host via NixOS modules (no separate
# `home-manager switch` step). Per-host program/dotfile config belongs in
# later increments; this just establishes the (mandatory) integration.
{ inputs, config, pkgs, ... }:
let
  stateVersion = config.system.stateVersion;
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    # Same links as on Arch: personal data and app state live in the shared
    # @vault subvolume (mounted at /vault, see hosts/orion/storage.nix).
    users.nyxiz = { config, ... }: let link = config.lib.file.mkOutOfStoreSymlink; in {
      home.stateVersion = stateVersion;
      home.packages = [
        pkgs.claude-code
        pkgs.codex
      ];
      # fish config is a symlink into the vault (below), so HM must not manage
      # ~/.config/fish; fish itself is enabled system-wide in users.nix.
      programs.git.enable = true;

      xdg = {
        enable = true; # XDG_{CONFIG,DATA,CACHE,STATE}_HOME at standard paths
        userDirs = {
          enable = true;
          createDirectories = false; # they are symlinks into /vault
          desktop = "/vault/Desktop";
          documents = "/vault/Documents";
          download = "/vault/Downloads";
          music = "/vault/Music";
          pictures = "/vault/Pictures";
          publicShare = "/vault/Public";
          templates = "/vault/Templates";
          videos = "/vault/Videos";
        };
        configFile = {
          "fish".source = link "/vault/AppData/fish";
          "nvim".source = link "/vault/AppData/nvim";
          "tmux".source = link "/vault/AppData/tmux";
          "zen".source = link "/vault/AppData/ZenBrowser";
          "Code".source = link "/vault/AppData/VSCode/Data";
        };
      };

      home.file = {
        "Desktop".source = link "/vault/Desktop";
        "Documents".source = link "/vault/Documents";
        "Downloads".source = link "/vault/Downloads";
        "Music".source = link "/vault/Music";
        "Pictures".source = link "/vault/Pictures";
        "Projects".source = link "/vault/Projects";
        "Public".source = link "/vault/Public";
        "Templates".source = link "/vault/Templates";
        "Videos".source = link "/vault/Videos";
        ".ssh".source = link "/vault/ssh";
        ".thunderbird".source = link "/vault/AppData/ThunderBird";
        ".vscode".source = link "/vault/AppData/VSCode/dotdir";
      };
    };
  };
}
