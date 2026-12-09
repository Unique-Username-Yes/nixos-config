{ config, lib, ... }:
let
  cfg = config.media-server;
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.sabnzbd.enable) {
    services.sabnzbd = {
      enable = true;
      group = cfg.group;
      configFile = null;
      settings.misc = {
        host = "0.0.0.0";
        port = cfg.services.sabnzbd.port;
        download_dir = "${dataDir}/usenet/intermediate";
        complete_dir = "${dataDir}/usenet/completed";
      };
    };

    systemd.services.sabnzbd.serviceConfig = {
      ProtectSystem = "strict";
      PrivateTmp = true;
      ReadWritePaths = [
        "${dataDir}/usenet"
        config.services.sabnzbd.stateDir
      ];
      InaccessiblePaths = [
        "-${dataDir}/media"
        "-${dataDir}/torrents"
      ];
    };
  };
}
