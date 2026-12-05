# Personal data symlinks into the shared vault when enabled; otherwise standard
# XDG user directories in $HOME are used.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  link = config.lib.file.mkOutOfStoreSymlink;
in
{
  xdg.enable = true; # XDG_{CONFIG,DATA,CACHE,STATE}_HOME at standard paths

  xdg.userDirs = lib.mkIf vault.enable {
    enable = true;
    createDirectories = false; # they are symlinks into the vault
    desktop = "${vault.path}/Desktop";
    documents = "${vault.path}/Documents";
    download = "${vault.path}/Downloads";
    music = "${vault.path}/Music";
    pictures = "${vault.path}/Pictures";
    publicShare = "${vault.path}/Public";
    templates = "${vault.path}/Templates";
    videos = "${vault.path}/Videos";
  };

  home.file = lib.mkIf vault.enable {
    "Desktop".source = link "${vault.path}/Desktop";
    "Documents".source = link "${vault.path}/Documents";
    "Downloads".source = link "${vault.path}/Downloads";
    "Music".source = link "${vault.path}/Music";
    "Pictures".source = link "${vault.path}/Pictures";
    "Projects".source = link "${vault.path}/Projects";
    "Public".source = link "${vault.path}/Public";
    "Templates".source = link "${vault.path}/Templates";
    "Videos".source = link "${vault.path}/Videos";
    ".thunderbird".source = link "${vault.path}/AppData/ThunderBird";
    ".vscode".source = link "${vault.path}/AppData/VSCode/dotdir";
    ".config/vesktop".source = link "${vault.path}/AppData/Vesktop";
    ".local/share/TelegramDesktop".source = link "${vault.path}/AppData/TelegramDesktop";
  };
}
