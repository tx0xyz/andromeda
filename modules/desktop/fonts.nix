# System fonts and fontconfig defaults (Inter for UI with full Cyrillic support,
# JetBrainsMono Nerd Font for monospace).
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.desktop.enable {
  fonts = {
    packages = [
      pkgs.inter
      pkgs.noto-fonts
      pkgs.noto-fonts-cjk-sans
      pkgs.noto-fonts-cjk-serif
      pkgs.noto-fonts-color-emoji
      pkgs.twemoji-color-font
      pkgs.cantarell-fonts
      pkgs.adwaita-fonts
      pkgs.dejavu_fonts
      pkgs.liberation_ttf
      pkgs.terminus_font
      pkgs.hack-font
      pkgs.rubik
      pkgs.readexpro
      pkgs.material-symbols
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.nerd-fonts.fira-code
    ];

    fontconfig = {
      defaultFonts = {
        sansSerif = [
          "Inter"
          "Noto Sans"
        ];
        monospace = [ "JetBrainsMono Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
      # Subpixel (LCD) anti-aliasing for RGB panels.
      subpixel.rgba = "rgb";
    };
  };
}
