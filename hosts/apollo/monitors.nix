# Physical monitor layout for apollo (MacBook Pro 14" M1 Pro, j314s).
# Note: 1964 = 4 * 491 (491 is prime), so Hyprland only accepts clean integer/fractional
# scales on native 3024x1964 (2 -> 1512x982, 1.33 -> 2268x1473). For a denser macOS
# "More Space" layout, switch mode to Apple DCP's HiDPI 3476x2256@120.000 with scale = 2
# (1738x1128) and set andromeda.dms.settings.frameBarSize = 43.
{
  andromeda.monitors.greeterLua = ''
    hl.monitor({ output = "eDP-1", mode = "3024x1964@120.000", position = "0x0", scale = 2, bitdepth = 10, vrr = 1 })
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
  '';
}
