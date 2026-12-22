# System-wide theming via Stylix (Base16) and native Material 3 palettes
# generated from the wallpaper at build time using matugen (pkgs.runCommand + IFD).
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  desktopEnabled = config.andromeda.profiles.desktop.enable;
  theme = config.andromeda.theme;
  enabled = desktopEnabled && theme.image != null;

  matugenPaletteFile =
    pkgs.runCommand "matugen-palette.json"
      {
        nativeBuildInputs = [
          pkgs.buildPackages.matugen
          pkgs.buildPackages.python3
        ];
      }
      ''
        matugen image ${lib.escapeShellArg "${theme.image}"} \
          --mode ${lib.escapeShellArg theme.polarity} \
          --type ${lib.escapeShellArg theme.schemeType} \
          --source-color-index 0 \
          --json hex > colors.json

        python3 - ${lib.escapeShellArg theme.polarity} colors.json "$out" <<'PY'
        import colorsys
        import json
        import sys

        polarity, src, dst = sys.argv[1], sys.argv[2], sys.argv[3]
        with open(src, "r", encoding="utf-8") as f:
            data = json.load(f)

        raw_colors = data["colors"]

        def extract_mode(mode):
            # matugen 4.x emits either colors.<mode>.<token> or colors.<token>.<mode>
            if mode in raw_colors and isinstance(raw_colors[mode], dict):
                return raw_colors[mode]
            return {
                k: (v.get(mode) if isinstance(v, dict) else v)
                for k, v in raw_colors.items()
            }

        def pick_from(pal, *keys, fallback="000000"):
            for k in keys:
                val = pal.get(k)
                if isinstance(val, dict):
                    val = val.get("color") or val.get("hex")
                if isinstance(val, str) and val:
                    return val.lstrip("#").lower()
            return fallback

        def to_entry(hex6):
            r, g, b = (int(hex6[i:i + 2], 16) for i in (0, 2, 4))
            return {"hex": f"#{hex6}", "rgb": f"{r},{g},{b}"}

        m3_tokens = [
            "background",
            "surface",
            "surface_container_lowest",
            "surface_container_low",
            "surface_container",
            "surface_container_high",
            "surface_container_highest",
            "surface_variant",
            "on_background",
            "on_surface",
            "on_surface_variant",
            "outline",
            "outline_variant",
            "shadow",
            "primary",
            "on_primary",
            "primary_container",
            "on_primary_container",
            "primary_fixed",
            "secondary",
            "on_secondary",
            "secondary_container",
            "on_secondary_container",
            "tertiary",
            "on_tertiary",
            "tertiary_container",
            "on_tertiary_container",
            "error",
            "on_error",
            "error_container",
            "on_error_container",
            "inverse_surface",
        ]

        material = {}
        for mode in ("dark", "light"):
            pal = extract_mode(mode)
            material[mode] = {
                tok: to_entry(pick_from(pal, tok, "surface", "background"))
                for tok in m3_tokens
            }

        palette = extract_mode(polarity)

        def pick(*keys, fallback="000000"):
            return pick_from(palette, *keys, fallback=fallback)

        def hex_to_hls(h):
            r, g, b = (int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))
            return colorsys.rgb_to_hls(r, g, b)

        def hls_to_hex(h, l, s):
            r, g, b = colorsys.hls_to_rgb(h % 1.0, max(0.0, min(1.0, l)), max(0.0, min(1.0, s)))
            return f"{round(r * 255):02x}{round(g * 255):02x}{round(b * 255):02x}"

        primary_hex = pick("primary", "source_color")
        p_h, p_l, p_s = hex_to_hls(primary_hex)
        # Keep semantic accents readable against dark/light surfaces while
        # harmonizing their hue and saturation with matugen's primary accent.
        target_l = max(0.64, min(0.76, p_l)) if polarity == "dark" else max(0.32, min(0.46, p_l))
        target_s = max(0.45, min(0.75, p_s))

        def harmonize(deg, l_bias=0.0, s_scale=1.0, blend=0.22):
            base_h = deg / 360.0
            diff = (p_h - base_h + 0.5) % 1.0 - 0.5
            h = (base_h + diff * blend) % 1.0
            return hls_to_hex(h, target_l + l_bias, target_s * s_scale)

        base16 = {
            "system": "base16",
            "name": f"Andromeda Matugen ({polarity})",
            "author": "matugen",
            "variant": polarity,
            "palette": {
                "base00": pick("surface_container_lowest", "background", "surface"),
                "base01": pick("surface_container", "surface_container_low", "surface"),
                "base02": pick("surface_container_highest", "surface_container_high", "surface_variant"),
                "base03": pick("outline", "outline_variant"),
                "base04": pick("on_surface_variant", "outline"),
                "base05": pick("on_surface", "on_background"),
                "base06": pick("on_background", "on_surface"),
                "base07": pick("inverse_surface", "on_surface"),
                "base08": harmonize(0),
                "base09": harmonize(28),
                "base0A": harmonize(52, l_bias=0.03),
                "base0B": harmonize(130, l_bias=-0.02),
                "base0C": harmonize(185, l_bias=-0.02),
                "base0D": primary_hex,
                "base0E": harmonize(295),
                "base0F": harmonize(18, l_bias=-0.12, s_scale=0.8),
            },
        }

        with open(dst, "w", encoding="utf-8") as f:
            json.dump({"base16": base16, "material": material}, f, indent=2)
        PY
      '';

  matugenPalette = builtins.fromJSON (builtins.readFile "${matugenPaletteFile}");
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  config = lib.mkIf enabled {
    andromeda.theme = {
      enable = true;
      material = matugenPalette.material;
    };

    stylix = {
      enable = true;
      autoEnable = true;
      image = theme.image;
      base16Scheme = matugenPalette.base16;
      polarity = theme.polarity;

      opacity.terminal = if theme.transparency.enable then theme.transparency.opacity else 1.0;

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      icons = {
        enable = true;
        package = pkgs.kdePackages.breeze-icons;
        dark = "breeze-dark";
        light = "breeze";
      };

      fonts = {
        sansSerif = {
          package = pkgs.inter;
          name = "Inter";
        };
        serif = {
          package = pkgs.noto-fonts;
          name = "Noto Serif";
        };
        monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
        sizes.terminal = 14;
      };

      targets = {
        plymouth.enable = false;
        grub.enable = lib.mkDefault false;
      };
    };

    home-manager.sharedModules = [
      {
        stylix.targets = {
          # Hyprland uses a Lua config (home/programs/hyprland/colors.nix).
          hyprland.enable = false;
          zen-browser.enable = false;
          # Keep custom MangoHud overlay layout and colors.
          mangohud.enable = false;
          # Styled directly in home/programs/nvf/ui.nix to avoid Stylix's
          # deprecated `vim.statusline.lualine.theme` option warning.
          nvf.enable = false;
          # Managed with native Material 3 palettes in home/programs/gtk.nix,
          # home/programs/qt/default.nix (Darkly + qt6ct-kde), home/programs/vesktop.nix,
          # home/programs/mpv.nix, home/programs/zathura.nix, and home/programs/vscode/theme.nix.
          gtk.enable = false;
          qt.enable = false;
          kde.enable = false;
          vesktop.enable = false;
          mpv.enable = false;
          zathura.enable = false;
          vscode.enable = false;
        };
      }
    ];
  };
}
