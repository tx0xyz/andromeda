# Lutris. The program and GE-Proton are declared here; its library state
# (database, game configs, UI settings) is written by Lutris itself, so it is
# only seeded from this directory when missing.
{
  lib,
  osConfig,
  pkgs,
  ...
}:
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  programs.lutris = {
    enable = true;
    # The games use the "ge-proton" runner.
    protonPackages = [ pkgs.proton-ge-bin ];
    extraPackages = [
      pkgs.mangohud
      pkgs.gamemode
    ];
  };

  home.activation.lutrisSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.local/share/lutris"
    run mkdir -p "$dst/games" "$dst/banners" "$dst/coverart"
    for f in lutris.conf pga.db; do
      [ -e "$dst/$f" ] || run install -m 644 ${./.}/"$f" "$dst/$f"
    done
    for d in games banners coverart; do
      for f in ${./.}/"$d"/*; do
        [ -e "$dst/$d/$(basename "$f")" ] || run install -m 644 "$f" "$dst/$d/"
      done
    done
  '';
}
