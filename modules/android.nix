{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.andromeda.profiles.android.enable {
  andromeda.unfreePackages = [ "android-studio" ];

  environment.systemPackages = [
    pkgs.android-studio
  ];
  nixpkgs.config.android_sdk.accept_license = true;
}
