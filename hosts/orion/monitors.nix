# Physical monitor layout and workspace assignments for host orion.
let
  monitor = {
    philips = "desc:Philips Consumer Electronics Company PHL346E2LA UK02237005922";
    rzd = "desc:RZD HDMI NA";
    xya = "desc:XYA AI27AXC 0x00000111";
    ancor = "desc:Ancor Communications Inc PA248 C9LMQS037003";
    mi = "desc:Xiaomi Corporation Mi Monitor 6644260003585";
  };
in
{
  andromeda.monitors = {
    greeterLua = ''
      hl.monitor({ output = "${monitor.rzd}", mode = "1920x1200@143.997", position = "720x0", scale = 1, vrr = 1 })
      hl.monitor({ output = "${monitor.ancor}", mode = "1920x1200@59.950", position = "0x0", scale = 1 })
      hl.monitor({ output = "${monitor.philips}", mode = "3440x1440@100.000", position = "3760x255", scale = 1 })
      hl.monitor({ output = "${monitor.xya}", mode = "3840x2160@75.000", position = "1200x255", scale = 1.5 })
      hl.monitor({ output = "${monitor.mi}", mode = "2560x1440@240.001", position = "3760x255", scale = 1, vrr = 2 })
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    '';

    workspaceRules = [
      {
        workspace = "1";
        monitor = monitor.philips;
        default = true;
      }
      {
        workspace = "1";
        monitor = monitor.mi;
        default = true;
      }
      {
        workspace = "1";
        monitor = monitor.rzd;
        default = true;
      }
      {
        workspace = "9";
        monitor = monitor.philips;
      }
      {
        workspace = "9";
        monitor = monitor.mi;
      }
      {
        workspace = "2";
        monitor = monitor.xya;
      }
      {
        workspace = "3";
        monitor = monitor.ancor;
      }
      {
        workspace = "3";
        monitor = monitor.xya;
      }
    ];
  };
}
