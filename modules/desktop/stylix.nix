# System-wide theming via Stylix with a Base16 palette generated from the
# wallpaper at build time using matugen (pkgs.runCommand + IFD).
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

  google-sans-flex = pkgs.stdenvNoCC.mkDerivation {
    pname = "google-sans-flex";
    version = "git";
    src = inputs.google-sans-flex;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm444 -t $out/share/fonts/truetype *.ttf
      runHook postInstall
    '';
    meta.license = lib.licenses.ofl;
  };

  matugenBase16 =
    pkgs.runCommand "matugen-base16.json"
      {
        nativeBuildInputs = [
          pkgs.matugen
          pkgs.python3
        ];
      }
      ''
        matugen image ${lib.escapeShellArg "${theme.image}"} \
          --mode ${lib.escapeShellArg theme.polarity} \
          --type ${lib.escapeShellArg theme.schemeType} \
          --source-color-index 0 \
          --json hex > colors.json

        python3 - ${lib.escapeShellArg theme.polarity} colors.json "$out" <<'PY'
        import json
        import sys

        polarity, src, dst = sys.argv[1], sys.argv[2], sys.argv[3]
        with open(src, "r", encoding="utf-8") as f:
            data = json.load(f)

        raw_colors = data["colors"]
        # matugen 4.x emits either colors.<polarity>.<token> or colors.<token>.<polarity>
        if polarity in raw_colors and isinstance(raw_colors[polarity], dict):
            palette = raw_colors[polarity]
        else:
            palette = {
                k: (v.get(polarity) if isinstance(v, dict) else v)
                for k, v in raw_colors.items()
            }

        def pick(*keys, fallback="000000"):
            for k in keys:
                val = palette.get(k)
                if isinstance(val, dict):
                    val = val.get("color") or val.get("hex")
                if isinstance(val, str) and val:
                    return val.lstrip("#").lower()
            return fallback

        scheme = {
            "system": "base16",
            "name": f"Andromeda Matugen ({polarity})",
            "author": "matugen",
            "variant": polarity,
            "palette": {
                "base00": pick("surface", "background"),
                "base01": pick("surface_container_low", "surface_variant", "surface"),
                "base02": pick("surface_container_high", "surface_variant", "outline_variant"),
                "base03": pick("outline", "outline_variant"),
                "base04": pick("on_surface_variant", "outline"),
                "base05": pick("on_surface", "on_background"),
                "base06": pick("on_background", "on_surface"),
                "base07": pick("inverse_surface", "on_surface"),
                "base08": pick("error", "tertiary"),
                "base09": pick("tertiary", "secondary"),
                "base0A": pick("secondary", "primary"),
                "base0B": pick("primary_fixed_dim", "primary"),
                "base0C": pick("tertiary_fixed_dim", "tertiary"),
                "base0D": pick("primary", "source_color"),
                "base0E": pick("secondary_fixed_dim", "secondary"),
                "base0F": pick("error_container", "tertiary_container", "error"),
            },
        }

        with open(dst, "w", encoding="utf-8") as f:
            json.dump(scheme, f, indent=2)
        PY
      '';
in
{
  imports = [ inputs.stylix.nixosModules.stylix ];

  config = lib.mkIf enabled {
    stylix = {
      enable = true;
      autoEnable = true;
      image = theme.image;
      base16Scheme = builtins.fromJSON (builtins.readFile "${matugenBase16}");
      polarity = theme.polarity;

      opacity.terminal = 0.80;

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      fonts = {
        sansSerif = {
          package = google-sans-flex;
          name = "Google Sans Flex";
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

      targets.plymouth.enable = false;
    };

    home-manager.sharedModules = [
      {
        stylix.targets = {
          # Hyprland uses a Lua config (home/programs/hyprland/colors.nix).
          hyprland.enable = false;
          # Profiles/extensions live in /vault/AppData; do not write through symlinks.
          vscode.enable = false;
          zen-browser.enable = false;
          # Keep custom MangoHud overlay layout and colors.
          mangohud.enable = false;
          # Styled directly in home/programs/nvf/ui.nix to avoid Stylix's
          # deprecated `vim.statusline.lualine.theme` option warning.
          nvf.enable = false;
        };
      }
    ];
  };
}
