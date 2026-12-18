# Custom Hyprland keybindings loaded after DMS defaults.
{
  inputs,
  lib,
  osConfig,
  ...
}:
let
  toLua = lib.generators.toLua { };
  bind =
    key: dsp: desc:
    ''hl.bind("${key}", ${dsp}, { description = "${desc}" })'';
  unbind = key: ''hl.unbind("${key}")'';
  exec = cmd: "hl.dsp.exec_cmd(${toLua cmd})";
  lines = lib.concatStringsSep "\n";

  # Stock DMS Hyprland keybinds, normally written once by `dms setup`.
  stockBinds = builtins.replaceStrings [ "{{TERMINAL_COMMAND}}" ] [ "kitty" ] (
    builtins.readFile "${inputs.dms}/core/internal/config/embedded/hypr-binds.lua"
  );

  binds = [
    # Overrides for DMS default bindings
    (unbind "ALT + CTRL + Q")
    (bind "ALT + CTRL + Q" (exec "dms ipc call powermenu toggle") "Toggle Power Menu")
    (unbind "SUPER + CTRL + Q")
    (bind "SUPER + CTRL + Q" (exec "dms ipc call lock lock") "Lock Screen")
    (unbind "SUPER + Y")
    (unbind "SUPER + T")
    (unbind "SUPER + D")
    (unbind "SUPER + P")
    (unbind "SUPER + Return")
    (unbind "SUPER + RETURN")
    (bind "SUPER + RETURN" (exec "kitty") "Launch Kitty")
    (unbind "SUPER + ALT + L")
    (unbind "SUPER + Delete")
    (unbind "SUPER + X")

    # Applications
    (bind "SUPER + E" (exec "dolphin") "Open File Manager")
    (bind "SUPER + T" (exec "Telegram") "Open Telegram")
    (bind "SUPER + D" (exec "vesktop") "Open Vesktop")
    (bind "SUPER + B" (exec "zen-beta") "Open Zen Browser")
    (bind "SUPER + SHIFT + B" (exec "helium") "Launch Helium Browser")

    # Window & layout management
    (bind "SUPER + X" ''hl.dsp.layout("togglesplit")'' "Toggle the split of the current window")
    (bind "SUPER + P" "hl.dsp.window.pseudo()" "Toggle pseudo for the current window")
    (bind "SUPER + SHIFT + G" "hl.dsp.group.toggle()" "Group: Toggle")
    (bind "SUPER + SHIFT + TAB" "hl.dsp.group.next()" "Group: Next")
    (bind "SUPER + C" ''hl.dsp.window.float({ action = "toggle" })'' "Window: Float/Tile")
  ];
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."hypr/dms/binds.lua".text = stockBinds;

  xdg.configFile."hypr/nix/binds.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/binds.nix); do not edit.
    ${lines binds}

    if hl.plugin.hyprcapture then
      hl.unbind("SUPER + SHIFT + S")
      hl.bind("SUPER + SHIFT + S", hl.plugin.hyprcapture.open, { description = "Take screenshot" })
    end

    if hl.plugin.hyprmission then
      hl.unbind("SUPER + TAB")
      hl.bind("SUPER + TAB", hl.plugin.hyprmission.toggle, { description = "Toggle HyprMission" })
    end
  '';
}
