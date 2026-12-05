# DMS user config is NOT managed by Nix: DMS rewrites these files itself
# (settings UI, theming, keybind editor). They are only seeded from this
# directory when missing and stay writable afterwards.
{ lib, osConfig, ... }:
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.activation.dmsSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    seed() {
      src="$1"; dst="$2"
      run mkdir -p "$dst"
      for f in "$src"/*; do
        [ -e "$dst/$(basename "$f")" ] || run install -m 644 "$f" "$dst/"
      done
    }
    seed ${./settings} "$HOME/.config/dms"
    seed ${./hypr} "$HOME/.config/hypr/dms"
  '';
}
