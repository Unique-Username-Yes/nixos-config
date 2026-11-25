{ config, lib, ... }:
let 
  cfg = config.media-server; 
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.sonarr.enable) {
    services.sonarr = {
      enable = true;
      group = cfg.group;
      settings.server.port = cfg.services.sonarr.port;
    };

    systemd.services.radarr.serviceConfig = {
      ProtectSystem = "strict";
      ReadWritePaths = [ dataDir config.services.radarr.dataDir ];
    };
  };
}
