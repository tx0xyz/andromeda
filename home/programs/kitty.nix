{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.kitty = {
    enable = true;
    # Override tinted-kitty's low-contrast tab bar colors (base00 vs base01).
    extraConfig = lib.mkIf hasTheme (
      lib.mkAfter (
        with config.lib.stylix.colors.withHashtag;
        ''
          active_tab_foreground   ${base00}
          active_tab_background   ${base0D}
          inactive_tab_foreground ${base04}
          inactive_tab_background ${base01}
          tab_bar_background      ${base00}
        ''
      )
    );
    # Prevent kitty-shell-integration.fish from wrapping sudo with TERMINFO=...,
    # which breaks doas-sudo-shim.
    shellIntegration.mode = "no-rc no-sudo";
    settings = {
      shell = "fish";
      remember_window_size = false;
      window_padding_width = 10;
      confirm_os_window_close = 0;
      cursor_shape = "beam";
      cursor_trail = 1;
      copy_on_select = true;
      strip_trailing_spaces = "smart";
      clipboard_control = "write-clipboard write-primary";
      touch_scroll_multiplier = "4.0";
      scrollback_lines = 100000;
      repaint_delay = 10;
      input_delay = 3;
      tab_bar_style = "powerline";
      tab_bar_align = "left";
      enabled_layouts = "splits,stack,tall";
    };
    keybindings = {
      "ctrl+c" = "copy_or_interrupt";
      "page_up" = "scroll_page_up";
      "page_down" = "scroll_page_down";
      "ctrl+plus" = "change_font_size all +1";
      "ctrl+equal" = "change_font_size all +1";
      "ctrl+kp_add" = "change_font_size all +1";
      "ctrl+minus" = "change_font_size all -1";
      "ctrl+underscore" = "change_font_size all -1";
      "ctrl+kp_subtract" = "change_font_size all -1";
      "ctrl+0" = "change_font_size all 0";
      "ctrl+kp_0" = "change_font_size all 0";
      "ctrl+shift+n" = "new_window";
      "ctrl+t" = "new_tab";
      "alt+h" = "previous_tab";
      "alt+:" = "next_tab";
      "ctrl+]" = "launch --location=hsplit --cwd=current";
      "ctrl+\\" = "launch --location=vsplit --cwd=current";
    };
  };

  fonts.fontconfig.enable = true;

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "kitty.desktop" ];
  };
}
