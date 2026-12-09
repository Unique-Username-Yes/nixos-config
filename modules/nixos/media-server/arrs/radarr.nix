{ config, lib, ... }:

let 
  cfg = config.media-server; 
in {
  config = lib.mkIf (cfg.enable && cfg.services.radarr.enable) {
    sops.secrets.radarr_api_key.restartUnits = [ "radarr.service" ];
    sops.templates."radarr.env".content = ''
      RADARR__AUTH__APIKEY=${config.sops.placeholder.radarr_api_key}
    '';

    services.radarr = {
      enable = true;
      group = cfg.group;
      environmentFiles = [ config.sops.templates."radarr.env".path ];
    };
  };
}
