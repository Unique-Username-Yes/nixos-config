{ config, lib, ... }:
let 
  cfg = config.media-server; 
in {
  config = lib.mkIf (cfg.enable && cfg.services.sonarr.enable) {
    sops.secrets.sonarr_api_key.restartUnits = [ "sonarr.service" ];
    sops.templates."sonarr.env".content = ''
      SONARR__AUTH__APIKEY=${config.sops.placeholder.sonarr_api_key}
    '';

    services.sonarr = {
      enable = true;
      group = cfg.group;
      settings.server.port = cfg.services.sonarr.port;
      environmentFiles = [ config.sops.templates."sonarr.env".path ];
    };
  };
}
