# Declarative XDG MIME associations and URL scheme handlers.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  profiles = osConfig.andromeda.profiles;
  isx86_64 = pkgs.stdenv.hostPlatform.isx86_64;
  textEditors = [
    "org.neovim.nvim.desktop"
    "code.desktop"
  ];
in
lib.mkIf profiles.desktop.enable {
  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Directories
      "inode/directory" = "org.kde.dolphin.desktop";

      # Images
      "image/*" = "org.gnome.Loupe.desktop";

      # Video & audio
      "video/*" = "mpv.desktop";
      "audio/*" = "mpv.desktop";
      "application/ogg" = "mpv.desktop";
      "application/x-matroska" = "mpv.desktop";
      "application/vnd.rn-realmedia" = "mpv.desktop";

      # PDF & documents (exact keys override "image/*" for DjVu)
      "application/pdf" = "org.pwmt.zathura.desktop";
      "application/epub+zip" = "org.pwmt.zathura.desktop";
      "image/vnd.djvu" = "org.pwmt.zathura.desktop";
      "image/vnd.djvu+multipage" = "org.pwmt.zathura.desktop";
      "application/postscript" = "org.pwmt.zathura.desktop";
      "application/x-cbz" = "org.pwmt.zathura.desktop";
      "application/x-cbr" = "org.pwmt.zathura.desktop";
      "application/x-cb7" = "org.pwmt.zathura.desktop";
      "application/x-cbt" = "org.pwmt.zathura.desktop";
      "application/vnd.comicbook+zip" = "org.pwmt.zathura.desktop";
      "application/vnd.comicbook-rar" = "org.pwmt.zathura.desktop";

      # All text & code (with VS Code as secondary fallback)
      "text/*" = textEditors;
      "application/json" = textEditors;
      "application/json5" = textEditors;
      "application/yaml" = textEditors;
      "application/x-yaml" = textEditors;
      "application/toml" = textEditors;
      "application/xml" = textEditors;
      "application/javascript" = textEditors;
      "application/ecmascript" = textEditors;
      "application/x-shellscript" = textEditors;
      "application/x-sh" = textEditors;
      "application/x-zerosize" = textEditors;
      "application/x-desktop" = textEditors;
      "application/sql" = textEditors;

      # Web browser (exact keys override "text/*" for HTML)
      "text/html" = "zen-beta.desktop";
      "application/xhtml+xml" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
      "x-scheme-handler/about" = "zen-beta.desktop";
      "x-scheme-handler/unknown" = "zen-beta.desktop";
      "x-scheme-handler/chrome" = "zen-beta.desktop";
      "application/x-extension-htm" = "zen-beta.desktop";
      "application/x-extension-html" = "zen-beta.desktop";
      "application/x-extension-shtml" = "zen-beta.desktop";
      "application/x-extension-xhtml" = "zen-beta.desktop";
      "application/x-extension-xht" = "zen-beta.desktop";

      # Archives
      "application/zip" = "org.kde.ark.desktop";
      "application/x-7z-compressed" = "org.kde.ark.desktop";
      "application/vnd.rar" = "org.kde.ark.desktop";
      "application/x-tar" = "org.kde.ark.desktop";
      "application/gzip" = "org.kde.ark.desktop";
      "application/x-compressed-tar" = "org.kde.ark.desktop";
      "application/x-bzip2-compressed-tar" = "org.kde.ark.desktop";
      "application/x-xz-compressed-tar" = "org.kde.ark.desktop";
      "application/x-zstd-compressed-tar" = "org.kde.ark.desktop";
      "application/zstd" = "org.kde.ark.desktop";
      "application/x-xz" = "org.kde.ark.desktop";
      "application/x-bzip2" = "org.kde.ark.desktop";

      # Office documents
      "application/msword" = "writer.desktop";
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = "writer.desktop";
      "application/vnd.oasis.opendocument.text" = "writer.desktop";
      "application/rtf" = "writer.desktop";
      "application/vnd.ms-excel" = "calc.desktop";
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "calc.desktop";
      "application/vnd.oasis.opendocument.spreadsheet" = "calc.desktop";
      "application/vnd.ms-powerpoint" = "impress.desktop";
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "impress.desktop";
      "application/vnd.oasis.opendocument.presentation" = "impress.desktop";

      # Mail & calendar (exact keys override "text/*" for calendar and vCard)
      "x-scheme-handler/mailto" = "thunderbird.desktop";
      "message/rfc822" = "thunderbird.desktop";
      "text/calendar" = "thunderbird.desktop";
      "text/vcard" = "thunderbird.desktop";
      "text/x-vcard" = "thunderbird.desktop";
      "x-scheme-handler/webcal" = "thunderbird.desktop";
      "x-scheme-handler/webcals" = "thunderbird.desktop";
      "x-scheme-handler/mid" = "thunderbird.desktop";
      "x-scheme-handler/net.thunderbird" = "thunderbird.desktop";
      "x-scheme-handler/news" = "thunderbird.desktop";
      "x-scheme-handler/nntp" = "thunderbird.desktop";
      "x-scheme-handler/snews" = "thunderbird.desktop";
      "x-scheme-handler/feed" = "thunderbird.desktop";
      "application/rss+xml" = "thunderbird.desktop";
      "application/x-extension-ics" = "thunderbird.desktop";
      "application/x-extension-rss" = "thunderbird.desktop";

      # Torrents
      "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
      "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";

      # Desktop URL schemes
      "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
      "x-scheme-handler/ton" = "org.telegram.desktop.desktop";
      "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
      "x-scheme-handler/discord" = "vesktop.desktop";
      "x-scheme-handler/bitwarden" = "bitwarden.desktop";
      "x-scheme-handler/vscode" = "code-url-handler.desktop";
      "x-scheme-handler/dms" = "dms-open.desktop";
    }
    // lib.optionalAttrs isx86_64 {
      "x-scheme-handler/spotify" = "spotify.desktop";
    }
    // lib.optionalAttrs profiles.ai.enable (
      {
        "x-scheme-handler/antigravity" = "antigravity-hub.desktop";
        "x-scheme-handler/t3code" = "t3code.desktop";
      }
      // lib.optionalAttrs isx86_64 {
        "x-scheme-handler/codex" = "chatgpt.desktop";
      }
    )
    // lib.optionalAttrs profiles.gaming.enable {
      "x-scheme-handler/steam" = "steam.desktop";
      "x-scheme-handler/steamlink" = "steam.desktop";
      "x-scheme-handler/heroic" = "com.heroicgameslauncher.hgl.desktop";
      "x-scheme-handler/curseforge" = "io.github.elyprismlauncher.ElyPrismLauncher.desktop";
      "x-scheme-handler/prismlauncher" = "io.github.elyprismlauncher.ElyPrismLauncher.desktop";
      "x-scheme-handler/elyprismlauncher" = "io.github.elyprismlauncher.ElyPrismLauncher.desktop";
      "application/x-modrinth-modpack+zip" = "io.github.elyprismlauncher.ElyPrismLauncher.desktop";
    };

    associations.removed = {
      "inode/directory" = "kitty-open.desktop";
      "image/*" = "kitty-open.desktop";
      "text/*" = "kitty-open.desktop";
      "application/zip" = "io.github.elyprismlauncher.ElyPrismLauncher.desktop";
      "x-scheme-handler/http" = lib.optional isx86_64 "chatgpt.desktop" ++ [
        "dms-open.desktop"
      ];
      "x-scheme-handler/https" = lib.optional isx86_64 "chatgpt.desktop" ++ [
        "dms-open.desktop"
      ];
      "text/html" = "dms-open.desktop";
      "application/xhtml+xml" = "dms-open.desktop";
    }
    // lib.optionalAttrs isx86_64 {
      "text/csv" = "chatgpt.desktop";
      "text/tab-separated-values" = "chatgpt.desktop";
      "application/vnd.ms-excel" = "chatgpt.desktop";
      "application/vnd.ms-excel.sheet.macroEnabled.12" = "chatgpt.desktop";
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "chatgpt.desktop";
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = "chatgpt.desktop";
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "chatgpt.desktop";
    };
  };
}
