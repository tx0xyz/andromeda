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
in
lib.mkIf config.andromeda.profiles.gaming.enable {
  andromeda.unfreePackages = lib.optionals isX86 [
    "steam"
    "steam-with-millennium"
    "steam-unwrapped"
    "steam-original"
    "steam-run"
  ];

  programs.steam = {
    enable = true;
    package = lib.mkDefault (if isX86 then pkgs.steamWithMillennium else pkgs.steam);
    extraPackages = with pkgs; [
      gamescope
      mangohud
    ];
    extraCompatPackages = lib.optionals isX86 [ pkgs.proton-ge-bin ];
    # Remote Play and the local game transfer ports.
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
