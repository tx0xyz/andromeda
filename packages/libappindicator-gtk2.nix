# GTK2 libappindicator (libappindicator.so.1) for Valve's native ARM64 Steam
# client (`steamui.so` dlopens `libappindicator.so.1` for StatusNotifierItem
# tray icons on Wayland, while nixpkgs dropped the GTK2 variant).
{
  lib,
  gtk2,
  glib,
  dbus-glib,
  json-glib,
  libdbusmenu-gtk3,
  libindicator,
  libappindicator-gtk3,
}:
let
  cCompatFlags = "-Wno-error -Wno-incompatible-pointer-types -Wno-implicit-function-declaration";

  libdbusmenu-gtk2 = libdbusmenu-gtk3.overrideAttrs (old: {
    pname = "libdbusmenu-gtk2";
    buildInputs = [
      glib
      dbus-glib
      json-glib
      gtk2
    ];
    env = (old.env or { }) // {
      NIX_CFLAGS_COMPILE = cCompatFlags;
    };
    configureFlags = [
      "CFLAGS=-Wno-error"
      "--sysconfdir=/etc"
      "--localstatedir=/var"
      "--with-gtk=2"
      "--disable-dumper"
      "--disable-scrollkeeper"
      "--disable-introspection"
      "--disable-vala"
    ];
    meta = old.meta // {
      pkgConfigModules = [
        "dbusmenu-glib-0.4"
        "dbusmenu-jsonloader-0.4"
        "dbusmenu-gtk-0.4"
      ];
    };
  });

  libindicator-gtk2 = libindicator.overrideAttrs (old: {
    pname = "libindicator-gtk2";
    buildInputs = [ gtk2 ];
    env = (old.env or { }) // {
      NIX_CFLAGS_COMPILE = cCompatFlags;
    };
    configureFlags = [
      "CFLAGS=-Wno-error"
      "--sysconfdir=/etc"
      "--localstatedir=/var"
      "--with-gtk=2"
    ];
  });
in
libappindicator-gtk3.overrideAttrs (old: {
  pname = "libappindicator-gtk2";
  propagatedBuildInputs = [
    gtk2
    libdbusmenu-gtk2
  ];
  buildInputs = [
    glib
    dbus-glib
    libindicator-gtk2
  ];
  env = (old.env or { }) // {
    NIX_CFLAGS_COMPILE = cCompatFlags;
  };
  configureFlags = [
    "CFLAGS=-Wno-error"
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--with-gtk=2"
    "--disable-introspection"
    "--disable-gtk-doc"
  ];
  postInstall = (old.postInstall or "") + ''
    test -f "$out/lib/libappindicator.so.1"
  '';
  meta = old.meta // {
    pkgConfigModules = [ "appindicator-0.1" ];
  };
})
