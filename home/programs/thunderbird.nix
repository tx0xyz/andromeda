{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  vault = osConfig.andromeda.user.vault;
  thunderbirdPkg =
    if vault.enable then
      # Use the existing shared profile in /vault instead of creating a new one.
      pkgs.symlinkJoin {
        name = "thunderbird-shared-profile";
        paths = [ pkgs.thunderbird ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram "$out/bin/thunderbird" --add-flags "-P default-release"
        '';
      }
    else
      pkgs.thunderbird;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.thunderbird = {
    enable = true;
    package = thunderbirdPkg;
  };

  home.file.".thunderbird" = lib.mkIf vault.enable {
    source = config.lib.file.mkOutOfStoreSymlink "${vault.path}/AppData/ThunderBird";
  };
}
