# System fonts: the set from Arch that is available in nixpkgs, plus Google
# Sans Flex (the UI font of the DMS/Qt setup, not in nixpkgs).
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  google-sans-flex = pkgs.stdenvNoCC.mkDerivation {
    pname = "google-sans-flex";
    version = "git";
    src = inputs.google-sans-flex;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm444 -t $out/share/fonts/truetype *.ttf
      runHook postInstall
    '';
    meta.license = pkgs.lib.licenses.ofl;
  };
in
lib.mkIf config.andromeda.profiles.desktop.enable {
  fonts = {
    packages = [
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
      google-sans-flex
    ];

    fontconfig = {
      defaultFonts = {
        sansSerif = [
          "Google Sans Flex"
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
