{ lib, ... }:
let
  inherit (lib) mkOption mkEnableOption types;
  mkService = name: port: {
    enable = mkEnableOption name;
    vpn = mkOption { type = types.bool; default = false; description = "Confine ${name} to the VPN namespace."; };
    port = mkOption { type = types.port; default = port; };
  };
in {
  imports = [
    ./storage.nix
    ./vpn.nix
    ./arrs/sonarr.nix
    ./arrs/radarr.nix
    ./arrs/prowlarr.nix
    ./dclients/qbittorrent.nix
    ./dclients/sabnzbd.nix
    ./plex.nix
  ];

  options.media-server = {
    enable = mkEnableOption "media server stack";

    dataDir = mkOption { 
      type = types.path; 
      default = "/data"; 
    };

    group = mkOption { 
      type = types.str; 
      default = "media"; 
    };

    storage = {
      dataDir = mkOption {
        type = types.path;
        example = "/data/data";
        description = "Root of the media layout (contains media/, torrents/, usenet/).";
      };
      directories = mkOption {
        type = types.listOf types.str;
        description = "Folders under dataDir kept at root:<group> 2775 (only if they exist).";
        default = [
          "media" "media/books" "media/movies" "media/music" "media/tv"
          "torrents" "torrents/books" "torrents/movies" "torrents/music" "torrents/tv"
          "usenet" "usenet/completed" "usenet/intermediate"
        ];
      };
    };

    vpn = {
      enable = mkEnableOption "VPN confinement";
      wgConfigFile = mkOption { 
        type = types.path; 
      };
      allowedIngress = mkOption { 
        type = types.listOf types.str; 
        default = [ "192.168.0.0/24" ]; 
      };
    };

    services = {
      plex        = mkService "Plex"        32400;
      qbittorrent = mkService "qbittorrent" 8080;
      sabnzbd     = mkService "sabnzbd"     8085;
      sonarr      = mkService "Sonarr"      8989;
      radarr      = mkService "Radarr"      7878;
      prowlarr    = mkService "Prowlarr"    9696;
    };
  };
}
