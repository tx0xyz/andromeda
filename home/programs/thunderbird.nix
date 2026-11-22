{ pkgs, ... }:
{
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
