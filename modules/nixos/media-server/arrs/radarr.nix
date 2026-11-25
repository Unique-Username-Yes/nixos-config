{ config, lib, ... }:

let 
  cfg = config.media-server; 
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.radarr.enable) {
    services.radarr = {
      enable = true;
      group = cfg.group;
    };

    systemd.services.radarr.serviceConfig = {
      ProtectSystem = "strict";
      ReadWritePaths = [ dataDir config.services.radarr.dataDir ];
    };
  };
}
