{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.thunderbird = {
    enable = true;
    # Use the existing shared profile instead of a new profile for this installation.
    package = pkgs.symlinkJoin {
      name = "thunderbird-shared-profile";
      paths = [ pkgs.thunderbird ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/thunderbird" --add-flags "-P default-release"
      '';
    };
  };
}
