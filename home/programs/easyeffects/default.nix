# EasyEffects: the service is declared here, but its settings (db) and presets
# are written by the GUI, so they are only seeded from this directory when
# missing.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  services.easyeffects.enable = true;

  home.activation.easyeffectsSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    seed() {
      src="$1"; dst="$2"
      run mkdir -p "$dst"
      for f in "$src"/*; do
        [ -e "$dst/$(basename "$f")" ] || run install -m 644 "$f" "$dst/"
      done
    }
    seed ${./db} "$HOME/.config/easyeffects/db"
    seed ${./input} "$HOME/.local/share/easyeffects/input"
  '';
}
