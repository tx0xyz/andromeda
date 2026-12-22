# Kanata keyboard remapping for the built-in Apple Silicon keyboard:
# - Tap Fn/Globe (KEY_FN = 464) -> slck (XKB grp:sclk_toggle on the `kanata` virtual device only)
# - Hold Fn/Globe (or combine with any key) -> preserve native hid_apple Fn
# - Swap Left Ctrl <-> Caps Lock
# Other keyboards keep the global grp:caps_toggle option.
{ config, lib, ... }:
lib.mkIf config.andromeda.profiles.kanata.enable {
  andromeda.keyboard.deviceKbOptions.kanata = lib.mkDefault "grp:sclk_toggle";

  services.kanata = {
    enable = true;
    keyboards.apple-spi = {
      extraDefCfg = ''
        process-unmapped-keys yes
        linux-dev-names-include ("Apple SPI Keyboard")
      '';
      config = ''
        (deflocalkeys-linux
          fn 464)

        (defsrc
          caps lctl fn)

        (defalias
          fn-lang (tap-hold-release 200 200 slck fn))

        (deflayer base
          lctl caps @fn-lang)
      '';
    };
  };
}
