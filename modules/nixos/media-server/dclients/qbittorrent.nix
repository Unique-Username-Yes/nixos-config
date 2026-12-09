{ config, lib, ... }:
let
  cfg = config.media-server;
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.qbittorrent.enable) {
    services.qbittorrent = {
      enable = true;
      group = cfg.group;
      webuiPort = cfg.services.qbittorrent.port;
    };

    systemd.services.qbittorrent.serviceConfig = {
      ProtectSystem = lib.mkForce "strict";
      PrivateTmp = lib.mkForce true;
      ReadWritePaths = [
        "${dataDir}/torrents"
        config.services.qbittorrent.profileDir
      ];
      InaccessiblePaths = [
        "-${dataDir}/media"
        "-${dataDir}/usenet"
      ];
    };
  };
}
