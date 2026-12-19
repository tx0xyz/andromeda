# Declarative Clash Verge Rev settings (TUN mode + Andromeda Material 3 theme)
# merged into verge.yaml on activation while keeping GUI-managed profiles and
# subscription URLs mutable and outside the Nix store.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  m3 = osConfig.andromeda.theme.material.${polarity};
  yamlFormat = pkgs.formats.yaml { };

  themeCss = ''
    :root {
      --background-color: ${m3.background.hex} !important;
      --selection-color: ${m3.primary_container.hex} !important;
    }

    body {
      background-color: ${m3.background.hex} !important;
      color: ${m3.on_surface.hex} !important;
    }

    .MuiPaper-root,
    .MuiCard-root {
      background-color: ${m3.surface_container.hex} !important;
      background-image: none !important;
      color: ${m3.on_surface.hex} !important;
    }

    .MuiDialog-paper,
    .MuiMenu-paper,
    .MuiPopover-paper {
      background-color: ${m3.surface_container_high.hex} !important;
      background-image: none !important;
      border: 1px solid ${m3.outline_variant.hex} !important;
    }

    ::-webkit-scrollbar {
      width: 6px;
      height: 6px;
      background-color: transparent;
    }

    ::-webkit-scrollbar-thumb {
      background-color: ${m3.outline_variant.hex};
      border-radius: 3px;
    }

    ::-webkit-scrollbar-thumb:hover {
      background-color: ${m3.primary.hex};
    }
  '';

  vergeSettings = yamlFormat.generate "clash-verge-settings.yaml" (
    {
      clash_core = "verge-mihomo";
      enable_tun_mode = true;
      enable_system_proxy = false;
      enable_auto_launch = false;
      enable_silent_start = osConfig.andromeda.clashVerge.autoStart;
      auto_check_update = false;
      tun_tray_icon = true;
    }
    // lib.optionalAttrs hasTheme {
      theme_mode = polarity;
      theme_setting = {
        primary_color = m3.primary.hex;
        secondary_color = m3.secondary.hex;
        primary_text = m3.on_surface.hex;
        secondary_text = m3.on_surface_variant.hex;
        info_color = m3.primary.hex;
        error_color = m3.error.hex;
        warning_color = m3.tertiary.hex;
        success_color = m3.secondary.hex;
        font_family = "${osConfig.stylix.fonts.sansSerif.name}, sans-serif";
        css_injection = themeCss;
      };
    }
  );
  # On Linux, mihomo's `auto-route` (with `strict-route: false`) already keeps
  # non-DNS LAN traffic direct via `not dport 53 lookup main suppress_prefixlength 0`
  # while routing port-53 queries into table 2022 for `dns-hijack`. Mobile/Android
  # subscriptions often ship `tun.route-exclude-address` containing RFC1918/ULA
  # ranges (10.0.0.0/8, 192.168.0.0/16, fc00::/7), which punches router DNS out of
  # table 2022 so DNS leaks to the router and bypasses mihomo's fake-ip/domain rules.
  # Clear `route-exclude-address` in both Clash Verge's own config.yaml and Global
  # Merge (profiles/Merge.yaml) so LAN DNS is hijacked cleanly while LAN stays direct.
  clashConfig = yamlFormat.generate "clash-verge-clash-config.yaml" {
    tun = {
      stack = "gvisor";
      auto-route = true;
      strict-route = false;
      auto-detect-interface = true;
      dns-hijack = [
        "any:53"
        "tcp://any:53"
      ];
      route-exclude-address = [ ];
    };
  };

  globalMergeConfig = yamlFormat.generate "clash-verge-global-merge.yaml" {
    tun = {
      route-exclude-address = [ ];
      dns-hijack = [
        "any:53"
        "tcp://any:53"
      ];
    };
  };

  dataDir = "${config.xdg.dataHome}/io.github.clash-verge-rev.clash-verge-rev";
in
lib.mkIf osConfig.andromeda.profiles.clashVerge.enable {
  home.activation.clashVergeConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    # Remove any GUI-generated autostart entry pointing to `.clash-verge-wrapped`
    # in /nix/store; autostart is managed declaratively via programs.clash-verge.autoStart.
    rm -f "${config.xdg.configHome}/autostart/Clash Verge.desktop"
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "yaml";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${dataDir}/verge.yaml";
      staticSettings = vergeSettings;
    }}
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "yaml";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${dataDir}/config.yaml";
      staticSettings = clashConfig;
    }}
    ${lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "yaml";
      empty = "{}";
      jqOperation = "$dynamic * $static";
      path = "${dataDir}/profiles/Merge.yaml";
      staticSettings = globalMergeConfig;
    }}
  '';
}
