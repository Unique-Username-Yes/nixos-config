{ config, pkgs, ... }:
let
  dataDir = "/data/data";
  compose = "${pkgs.docker-compose}/bin/docker-compose -p media --project-directory /var/lib/media-stack -f ${./compose.yaml} --env-file ${envFile}";
  envFile = config.sops.templates."media-stack.env".path;
in {
  hardware.nvidia-container-toolkit.enable = true;

  sops.secrets.wireguard_private_key = { };
  sops.secrets.wireguard_addresses = { };
  sops.secrets.recyclarr_api_key = { };
  sops.templates."media-stack.env" = {
    content = ''
      WIREGUARD_PRIVATE_KEY=${config.sops.placeholder.wireguard_private_key}
      WIREGUARD_ADDRESSES=${config.sops.placeholder.wireguard_addresses}
      RECYCLARR_API_KEY=${config.sops.placeholder.recyclarr_api_key}
    '';
    restartUnits = [ "media-stack.service" ]; # secret changed -> recreate containers
  };

  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/6cc64ac3-11a6-4319-a3cd-a70d82de395b";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  networking.firewall = {
    allowedTCPPorts = [ 32400 ];
    allowedUDPPorts = [ 32410 32412 32413 32414 ];
  };

  users.groups.media.gid = 965; # matches the files already on the drive
  users.users.media = { isSystemUser = true; uid = 965; group = "media"; };

  systemd.tmpfiles.rules = [
    "z ${dataDir}                             2775 root   media - -"
    "z ${dataDir}/media                       2775 root   media - -"
    "z ${dataDir}/media/tv                    2775 root   media - -"
    "z ${dataDir}/media/movies                2775 root   media - -"
    "z ${dataDir}/torrents                    2775 root   media - -"
    "z ${dataDir}/torrents/tv                 2775 root   media - -"
    "z ${dataDir}/torrents/movies             2775 root   media - -"
    "z ${dataDir}/usenet                      2775 root   media - -"
    "z ${dataDir}/usenet/completed            2775 root   media - -"
    "d /var/lib/media-stack/config            2775 media  media - -"
    "d /var/lib/media-stack/config/recyclarr  0755 media  media - -"
  ];

  virtualisation.docker.enable = true;

  systemd.services.media-stack = {
    wantedBy = [ "multi-user.target" ];
    requires = [ "docker.service" ];
    after = [ "docker.service" ];
    unitConfig.RequiresMountsFor = dataDir; 
    reloadIfChanged = true; 
    environment = { 
      PUID = "965"; PGID = "965"; UMASK = "002"; TZ = config.time.timeZone;
      DATA_DIR = dataDir; CONFIG_DIR = "/var/lib/media-stack/config";
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "${pkgs.systemd}/bin/systemd-tmpfiles --create --prefix=${dataDir}"; 
      ExecStart = "${compose} up -d --remove-orphans";
      ExecReload = "${compose} up -d --remove-orphans";
      ExecStop = "${compose} down"; 
      TimeoutStartSec = "15min";
    };
  };
}
