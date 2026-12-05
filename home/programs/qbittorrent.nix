# qBittorrent with declarative download path while keeping GUI state writable.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  crudini = lib.getExe pkgs.crudini;
  downloadDir = "${config.home.homeDirectory}/Downloads/Torrent";
  confFile = "${config.xdg.configHome}/qBittorrent/qBittorrent.conf";
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  home.packages = [ pkgs.qbittorrent ];

  home.activation.qbittorrentConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p ${lib.escapeShellArg downloadDir}
    run mkdir -p ${lib.escapeShellArg "${config.xdg.configHome}/qBittorrent"}
    [ -e ${lib.escapeShellArg confFile} ] || run touch ${lib.escapeShellArg confFile}
    run ${crudini} --set ${lib.escapeShellArg confFile} LegalNotice Accepted true
    run ${crudini} --set ${lib.escapeShellArg confFile} BitTorrent 'Session\DefaultSavePath' ${lib.escapeShellArg downloadDir}
    run ${crudini} --set ${lib.escapeShellArg confFile} BitTorrent 'Session\TempPathEnabled' false
    run ${crudini} --set ${lib.escapeShellArg confFile} Preferences 'Downloads\SavePath' ${lib.escapeShellArg downloadDir}
  '';
}
