{ config, lib, ... }:

let 
  cfg = config.media-server; 
in 
{
  config = lib.mkIf cfg.enable {
    users.groups.${cfg.group}.gid = 965;

    systemd.tmpfiles.rules = map
      (d: "z ${cfg.storage.dataDir}/${d} 2775 root ${cfg.group} - -")
      cfg.storage.directories;
  };
}
