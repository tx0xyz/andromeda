# Hyprland monitor-to-workspace assignments (applied only when connected).
{ lib, ... }:
let
  toLua = lib.generators.toLua { };

  monitor = {
    philips = "desc:Philips Consumer Electronics Company PHL346E2LA UK02237005922";
    rzd = "desc:RZD HDMI NA";
    xya = "desc:XYA AI27AXC 0x00000111";
    ancor = "desc:Ancor Communications Inc PA248 C9LMQS037003";
    mi = "desc:Xiaomi Corporation Mi Monitor 6644260003585";
  };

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
in
{
  xdg.configFile."hypr/nix/monitors.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/monitors.nix); do not edit.
    local workspace_rules = ${toLua workspaceRules}
    local function apply_workspace_rules()
      for _, rule in ipairs(workspace_rules) do
        if hl.get_monitor(rule.monitor) ~= nil then
          hl.workspace_rule(rule)
        end
      end
    end
    apply_workspace_rules()
    hl.on("monitor.added", apply_workspace_rules)
  '';
}
