# PineconeMC (ElyPrismLauncher fork) with declarative settings merged via crudini
# and portable instance storage path driven by andromeda.gaming.gamesDir.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  gamesDir = osConfig.andromeda.gaming.gamesDir;
  dataDir = "${config.xdg.dataHome}/ElyPrismLauncher";
  cfgFile = "${dataDir}/elyprismlauncher.cfg";
  instancesDir = if gamesDir != null then "${gamesDir}/minecraft/instances" else "instances";

  iniFormat = pkgs.formats.ini { };
  staticCfg = iniFormat.generate "pineconemc-static.cfg" {
    General = {
      ApplicationTheme = "system";
      IconTheme = "pe_colored";
      AutomaticJavaDownload = false;
      AutomaticJavaSwitch = true;
      JavaPath = "${pkgs.jdk21}/bin/java";
      GarbageCollectorPreset = "ZGC";
      MinMemAlloc = 512;
      MaxMemAlloc = 10240;
      InstanceDir = instancesDir;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [
    (pkgs.pineconemc.override {
      jdks = [
        pkgs.jdk8
        pkgs.jdk17
        pkgs.jdk21
      ];
    })
  ];

  home.activation.pineconemcConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${lib.escapeShellArg dataDir}
    ${lib.optionalString (gamesDir != null) ''
      run mkdir -p ${lib.escapeShellArg instancesDir}
    ''}
    if [ ! -e ${lib.escapeShellArg cfgFile} ] && [ -z "''${DRY_RUN:-}" ]; then
      printf '[General]\n' > ${lib.escapeShellArg cfgFile}
    fi
    run ${lib.getExe pkgs.crudini} --merge --ini-options=nospace ${lib.escapeShellArg cfgFile} < ${staticCfg}
  '';
}
