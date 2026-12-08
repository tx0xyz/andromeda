# Physical monitor layout and workspace assignments for host orion.
let
  monitor = {
    xya = "desc:XYA AI27AXC 0x00000111";
    mi = "desc:Xiaomi Corporation Mi Monitor 6644260003585";
  };
in
{
  # Early KMS modes for the attached displays so amdgpu initializes at target
  # resolution/refresh during initrd/Plymouth instead of modesetting when greetd starts.
  boot.kernelParams = [
    "video=DP-2:2560x1440@240"
    "video=DP-3:3840x2160@75"
  ];

  andromeda.monitors = {
    greeterLua = ''
      hl.monitor({ output = "${monitor.xya}", mode = "3840x2160@75.000", position = "1200x255", scale = 1.5, bitdepth = 10 })
      hl.monitor({ output = "${monitor.mi}", mode = "2560x1440@240.001", position = "3760x255", scale = 1, vrr = 2, bitdepth = 10 })
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    '';

    workspaceRules = [
      {
        workspace = "1";
        monitor = monitor.mi;
        default = true;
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
        monitor = monitor.xya;
      }
    ];
  };
}
