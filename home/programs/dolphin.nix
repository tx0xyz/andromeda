# Dolphin file manager and settings (from Arch), applied key by key with
# HM's qt.kde.settings (kwriteconfig6) so the files stay writable for the apps.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [
    pkgs.kdePackages.dolphin
    # KIO daemons (kiod6 / kpasswdserver6), thumbnails, and protocols for SMB, trash, MTP, etc.
    pkgs.kdePackages.kio
    pkgs.kdePackages.kio-extras
    pkgs.kdePackages.ffmpegthumbs
    pkgs.kdePackages.kdegraphics-thumbnailers
  ];

  qt.kde.settings = {
    dolphinrc = {
      General = {
        GlobalViewProps = false;
        RememberOpenedTabs = false;
        ShowFullPath = true;
        ShowStatusBar = "FullWidth";
      };
      DetailsMode.PreviewSize = 32;
      MainWindow.MenuBar = "Disabled";
      "KFileDialog Settings" = {
        "Places Icons Auto-resize" = false;
        "Places Icons Static Size" = 22;
      };
    };

    kiorc = {
      Confirmations = {
        ConfirmDelete = true;
        ConfirmEmptyTrash = true;
        ConfirmTrash = false;
      };
      "Executable scripts".behaviourOnLaunch = "alwaysAsk";
    };

    # Shared by all KDE apps, including the file dialogs Dolphin opens.
    kdeglobals = {
      General.TerminalApplication = "kitty -1";
      "KFileDialog Settings" = {
        "Allow Expansion" = false;
        "Automatically select filename extension" = true;
        "Breadcrumb Navigation" = false;
        "Show Full Path" = false;
        "Show Inline Previews" = true;
        "Show Preview" = false;
        "Show Speedbar" = true;
        "Show hidden files" = false;
        "Sort by" = "Date";
        "Sort directories first" = true;
        "Sort hidden files last" = false;
        "Sort reversed" = false;
        "Speedbar Width" = 170;
        "View Style" = "Detail";
      };
      PreviewSettings = {
        EnableRemoteFolderThumbnail = false;
        MaximumRemoteSize = 0;
      };
    };
  };
}
