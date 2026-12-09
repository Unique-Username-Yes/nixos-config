{ config, lib, ... }:

let 
  cfg = config.media-server; 
in {
  config = lib.mkIf (cfg.enable && cfg.services.plex.enable) {
    services.plex = {
      enable = true;
      group = cfg.group;
      openFirewall = true;
    };
  };
}
