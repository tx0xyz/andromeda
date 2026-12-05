{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.kitty = {
    enable = true;
    # Colors and tab bar come from DMS (matugen writes these files).
    extraConfig = ''
      include dank-tabs.conf
      include dank-theme.conf
    '';
    font = {
      name = "JetBrains Mono Nerd Font";
      size = 14;
    };
    settings = {
      shell = "fish";
      shell_integration = "enabled";
      background_opacity = "0.80";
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

  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  fonts.fontconfig.enable = true;
}
