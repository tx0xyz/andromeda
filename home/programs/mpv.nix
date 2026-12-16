# mpv media player with uosc, thumbfast, MPRIS, and native Material 3 colors.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  m3 = osConfig.andromeda.theme.material.${polarity};
  h = role: m3.${role}.hex;
  raw = role: lib.removePrefix "#" (h role);
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.mpv = {
    enable = true;
    scripts = with pkgs.mpvScripts; [
      uosc
      thumbfast
      mpris
      autoload
    ];

    config = {
      vo = "gpu-next";
      gpu-api = "vulkan";
      hwdec = "auto-safe";
      osc = false;
      osd-bar = false;
      border = false;
      force-window = true;
      audio-display = "embedded-first";
      keep-open = true;
      save-position-on-quit = true;
      screenshot-directory = "~/Pictures/Screenshots";
      screenshot-format = "png";
    }
    // lib.optionalAttrs hasTheme {
      background-color = h "surface_container_lowest";
      osd-font = config.stylix.fonts.sansSerif.name;
      sub-font = config.stylix.fonts.sansSerif.name;
      osd-color = h "on_surface";
      osd-back-color = h "surface_container";
      osd-border-color = h "surface_container";
      osd-shadow-color = h "shadow";
    };

    scriptOpts = {
      uosc = {
        timeline_style = "line";
        timeline_line_width = 3;
        top_bar = "no-border";
        refine = "text_width";
        controls = "menu,gap,subtitles,<has_many_audio>audio,<has_many_video>video,<has_many_edition>editions,<stream>stream-quality,gap,space,speed,space,shuffle,loop-playlist,loop-file,gap,prev,items,next,gap,fullscreen";
      }
      // lib.optionalAttrs hasTheme {
        color = lib.concatMapAttrsStringSep "," (k: v: "${k}=${v}") {
          foreground = raw "primary";
          foreground_text = raw "on_primary";
          background = raw "surface_container_lowest";
          background_text = raw "on_surface";
          curtain = raw "surface_container_lowest";
          success = raw "tertiary";
          error = raw "error";
        };
      };

      thumbfast = {
        network = true;
        hwdec = true;
        max_height = 200;
        max_width = 200;
      };
    };

    extraInput = ''
      MBTN_RIGHT  script-binding uosc/menu
      menu        script-binding uosc/menu
      tab         script-binding uosc/toggle-ui
      space       cycle pause                         #! Play / Pause
      o           script-binding uosc/open-file       #! Open file
      p           script-binding uosc/items           #! Playlist
      s           script-binding uosc/subtitles       #! Subtitles
      a           script-binding uosc/audio           #! Audio tracks
      v           script-binding uosc/video           #! Video tracks
      c           script-binding uosc/chapters        #! Chapters
    '';
  };
}
