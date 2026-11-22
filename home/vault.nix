# Personal data lives in the shared @vault subvolume (/vault); the home dirs
# are symlinks into it, same as on Arch. Also points the XDG user dirs there.
{ config, ... }:
let
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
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
    ".thunderbird".source = link "/vault/AppData/ThunderBird";
    ".vscode".source = link "/vault/AppData/VSCode/dotdir";
    ".config/vesktop".source = link "/vault/AppData/Vesktop";
    ".local/share/TelegramDesktop".source = link "/vault/AppData/TelegramDesktop";
  };
}
