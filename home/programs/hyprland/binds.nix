# Custom Hyprland keybindings loaded after DMS defaults.
{ lib, osConfig, ... }:
let
  toLua = lib.generators.toLua { };
  bind =
    key: dsp: desc:
    ''hl.bind("${key}", ${dsp}, { description = "${desc}" })'';
  exec = cmd: "hl.dsp.exec_cmd(${toLua cmd})";
  lines = lib.concatStringsSep "\n";

  binds = [
    (bind "SUPER + E" (exec "dolphin") "Open File Manager")
    (bind "SUPER + T" (exec "Telegram") "Open Telegram")
    (bind "SUPER + D" (exec "vesktop") "Open Vesktop")
    (bind "SUPER + B" (exec "zen-beta") "Open Zen Browser")
    (bind "SUPER + X" ''hl.dsp.layout("togglesplit")'' "Toggle the split of the current window")
    (bind "SUPER + P" "hl.dsp.window.pseudo()" "Toggle pseudo for the current window")
    (bind "SUPER + SHIFT + G" "hl.dsp.group.toggle()" "Group: Toggle")
    (bind "SUPER + SHIFT + TAB" "hl.dsp.group.next()" "Group: Next")
    (bind "SUPER + C" ''hl.dsp.window.float({ action = "toggle" })'' "Window: Float/Tile")
  ];
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."hypr/nix/binds.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/binds.nix); do not edit.
    ${lines binds}
  '';
}
