# Helium browser wrapped with Wayland and hardware video decode flags.
{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  heliumBase = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;
  heliumWrapped = pkgs.symlinkJoin {
    name = "helium-wrapped";
    paths = [ heliumBase ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/helium" \
        --add-flags "--ozone-platform-hint=auto" \
        --add-flags "--enable-features=AcceleratedVideoDecodeLinuxGL" \
        --add-flags "--enable-wayland-ime"
    '';
  };
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ heliumWrapped ];
}
