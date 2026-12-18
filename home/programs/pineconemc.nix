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
      GarbageCollectorPreset = "ZGC";
      MinMemAlloc = osConfig.andromeda.gaming.pineconemc.minMemAlloc;
      MaxMemAlloc = osConfig.andromeda.gaming.pineconemc.maxMemAlloc;
      InstanceDir = instancesDir;
    };
  };
in
lib.mkIf osConfig.andromeda.profiles.gaming.enable {
  home.packages = [ pkgs.pineconemc ];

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
