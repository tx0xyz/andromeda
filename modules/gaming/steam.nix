# Steam. On x86_64 uses Millennium + Proton-GE (library on /games/SteamLibrary);
# on aarch64 uses Aurora's native ARM64 launcher with bundled Aurora-Proton11-9.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  isX86 = pkgs.stdenv.hostPlatform.isx86_64;
  steamBase = if isX86 then pkgs.steamWithMillennium else pkgs.steam;
  libappindicatorGtk2 = pkgs.callPackage ../../packages/libappindicator-gtk2.nix { };

  # Aurora's open-source ARM64 steam-unwrapped ships steam.desktop (Icon=steam)
  # without any `steam` icon, and breeze-icons has none; reuse Valve's official
  # hicolor and pixmap icons from upstream nixpkgs steam-unwrapped.
  steamIcons = pkgs.runCommand "steam-icons" { } ''
    mkdir -p "$out/share"
    cp -r "${pkgs.steam-unwrapped}/share/icons" "$out/share/icons"
    cp -r "${pkgs.steam-unwrapped}/share/pixmaps" "$out/share/pixmaps"
    test -f "$out/share/icons/hicolor/256x256/apps/steam.png"
  '';
in
lib.mkIf config.andromeda.profiles.gaming.enable {
  andromeda.unfreePackages = [
    "steam-unwrapped"
  ]
  ++ lib.optionals isX86 [
    "steam"
    "steam-with-millennium"
    "steam-original"
    "steam-run"
  ];

  # Allow GTK 2 on aarch64 for libappindicator-gtk2 (matching Aurora's steam/fhs.nix).
  nixpkgs.config.problems.handlers."gtk+".broken = lib.mkIf (!isX86) (lib.mkDefault "warn");

  environment.systemPackages = lib.optionals (!isX86) [ steamIcons ];

  programs.steam = {
    enable = true;
    package = lib.mkDefault (
      steamBase.override (prev: {
        # Prefer FHS /usr/bin over /run/wrappers/bin inside Steam's bwrap sandbox:
        # security wrappers with file capabilities (like gamescope with capSysNice)
        # fail under PR_SET_NO_NEW_PRIVS (`capset: Operation not permitted`), while
        # host invocations outside Steam keep /run/wrappers/bin/gamescope.
        extraProfile = (prev.extraProfile or "") + ''
          export PATH="/usr/bin:$PATH"
        '';
        extraLibraries =
          p:
          (if prev ? extraLibraries then prev.extraLibraries p else [ ])
          ++ lib.optionals (!isX86) [ libappindicatorGtk2 ];
      })
    );
    extraPackages =
      with pkgs;
      [
        gamescope
        mangohud
      ]
      ++ lib.optionals (!isX86) [ steamIcons ];
    extraCompatPackages = lib.optionals isX86 [ pkgs.proton-ge-bin ];
    # Remote Play and the local game transfer ports.
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
