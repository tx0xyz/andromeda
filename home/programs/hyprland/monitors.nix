# Hyprland monitor-to-workspace assignments (applied only when connected).
{ lib, osConfig, ... }:
let
  toLua = lib.generators.toLua { };
  workspaceRules = osConfig.andromeda.monitors.workspaceRules;
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  xdg.configFile."hypr/nix/monitors.lua".text = ''
    -- Generated from Nix (home/programs/hyprland/monitors.nix); do not edit.
    ${osConfig.andromeda.monitors.greeterLua}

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
