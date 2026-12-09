{ config, lib, ... }:

let 
  cfg = config.media-server; 
  dataDir = cfg.storage.dataDir;
in {
  config = lib.mkIf (cfg.enable && cfg.services.prowlarr.enable) {
    sops.secrets.prowlarr_api_key.restartUnits = [ "prowlarr.service" ];
    sops.templates."prowlarr.env".content = ''
      PROWLARR__AUTH__APIKEY=${config.sops.placeholder.prowlarr_api_key}
    '';

    services.prowlarr = {
      enable = true;
      settings.server.port = cfg.services.prowlarr.port;
      environmentFiles = [ config.sops.templates."prowlarr.env".path ];
    };

    systemd.services.prowlarr.serviceConfig.InaccessiblePaths = [ "-${dataDir}" ];
  };
}
