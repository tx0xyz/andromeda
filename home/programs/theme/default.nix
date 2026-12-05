# GTK (adw-gtk3), Qt (qt6ct + Darkly) and KDE look. Colours are updated by DMS
# (matugen) at runtime in DankMatugen.colors and kdeglobals.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # qt6ct patched to work with KDE applications (Arch 'qt6ct-kde', patch from
  # its PKGBUILD: KDE color schemes, icon themes and QQC2 desktop style).
  qt6ct-kde = pkgs.qt6Packages.qt6ct.overrideAttrs (old: {
    pname = "qt6ct-kde";
    patches = (old.patches or [ ]) ++ [ ./qt6ct-shenanigans.patch ];
    buildInputs = old.buildInputs ++ [
      pkgs.kdePackages.kconfig
      pkgs.kdePackages.kcolorscheme
      pkgs.kdePackages.kiconthemes
      pkgs.kdePackages.qqc2-desktop-style
      pkgs.qt6Packages.qtdeclarative
    ];
  });
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    # DMS only themes GTK when gtk.css imports its generated colours.
    gtk3.extraCss = ''@import url("dank-colors.css");'';
    gtk4.extraCss = ''@import url("dank-colors.css");'';
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # Cursor theme for GTK and for X11 apps (Steam, Wine, Java): besides the env
  # vars this writes ~/.icons/default/index.theme and Xresources, the places
  # sandboxed or old X11 clients actually look at.
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    dotIcons.enable = true;
  };

  home.packages = [
    qt6ct-kde
    pkgs.darkly
  ];
  home.sessionVariables.QT_QPA_PLATFORMTHEME = "qt6ct";

  xdg.configFile."qt6ct/qt6ct.conf".text = ''
    [Appearance]
    color_scheme_path=${config.home.homeDirectory}/.local/share/color-schemes/DankMatugen.colors
    custom_palette=true
    standard_dialogs=default
    style=Darkly

    [Fonts]
    fixed="JetBrainsMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"
    general="JetBrainsMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,,0,0"

    [Interface]
    activate_item_on_single_click=1
    buttonbox_layout=2
    cursor_flash_time=1000
    dialog_buttons_have_icons=1
    double_click_interval=400
    gui_effects=@Invalid()
    keyboard_scheme=2
    menus_have_icons=true
    show_shortcuts_in_context_menus=true
    stylesheets=@Invalid()
    toolbutton_style=4
    underline_shortcut=1
    wheel_scroll_lines=3

    [Troubleshooting]
    force_raster_widgets=1
    ignored_applications=@Invalid()
  '';

  home.activation.themeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.config/qt6ct/colors"

    # kdeglobals in the KDE colour-scheme format; DMS switches it afterwards
    # with plasma-apply-colorscheme.
    scheme="$HOME/.local/share/color-schemes/DankMatugenDark.colors"
    if [ ! -e "$HOME/.config/kdeglobals" ] && [ -e "$scheme" ]; then
      run install -m 644 "$scheme" "$HOME/.config/kdeglobals"
    fi
  '';
}
