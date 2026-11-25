{ config, lib, ... }:

let 
  cfg = config.media-server; 
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.prowlarr.enable) {
    services.prowlarr = {
      enable = true;
      settings.server.port = cfg.services.prowlarr.port;
    };

    systemd.services.radarr.serviceConfig = {
      ProtectSystem = "strict";
      ReadWritePaths = [ dataDir config.services.radarr.dataDir ];
    };
  };
}
