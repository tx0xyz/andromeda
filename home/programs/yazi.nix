{
  config,
  lib,
  osConfig,
  ...
}:
let
  hasTheme = osConfig.andromeda.profiles.desktop.enable && osConfig.andromeda.theme.image != null;
in
{
  programs.yazi = {
    enable = true;
    # `y` changes the shell directory on exit.
    shellWrapperName = "y";

    # Improve statusline pill and selection contrast over Stylix's defaults
    # (Stylix sets mode.*_alt.bg = base00, which blends into the terminal bg).
    theme = lib.mkIf hasTheme (
      with config.lib.stylix.colors.withHashtag;
      {
        mode = {
          normal_alt = lib.mkForce {
            fg = base05;
            bg = base02;
          };
          select_alt = lib.mkForce {
            fg = base05;
            bg = base02;
          };
          unset_alt = lib.mkForce {
            fg = base05;
            bg = base02;
          };
        };

        status.overall = {
          fg = base05;
          bg = base01;
        };

        indicator.current = lib.mkForce {
          fg = base05;
          bg = base02;
          bold = true;
        };
      }
    );
  };
}
