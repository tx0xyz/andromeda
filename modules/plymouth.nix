# Boot splash. When enabled, draws the configured theme (and LUKS/FIDO2 prompt
# in the systemd initrd). Always sets `boot.plymouth.enable` explicitly so
# disabling the option actually disables Plymouth on platforms like Aurora.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.andromeda.boot.plymouth;
in
lib.mkMerge [
  {
    boot.plymouth.enable = cfg.enable;
  }
  (lib.mkIf cfg.enable {
    boot.plymouth = {
      theme = cfg.theme;
      font = lib.mkDefault "${pkgs.terminus_font_ttf}/share/fonts/truetype/TerminusTTF.ttf";
    };
  })
]
