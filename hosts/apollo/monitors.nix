# Physical monitor layout for apollo (MacBook Pro 14" M1 Pro, j314s).
# Uses Apple DCP's HiDPI mode 3476x2256@120 with scale = 2 (1738x1128 logical),
# matching macOS "More Space" without fractional compositor scaling.
{
  andromeda.monitors.greeterLua = ''
    hl.monitor({ output = "eDP-1", mode = "3476x2256@120.000", position = "0x0", scale = 2, bitdepth = 10, vrr = 1 })
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
  '';
}
