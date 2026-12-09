{ config, lib, ... }:

let 
  cfg = config.media-server; 
  enabled = lib.filterAttrs (_: s: s.enable) cfg.services;
in 
{
  config = lib.mkIf cfg.enable {
    users.groups.${cfg.group}.gid = 965;

    systemd.tmpfiles.rules = map
      (d: "z ${cfg.storage.dataDir}/${d} 2775 root ${cfg.group} - -")
      cfg.storage.directories;

    systemd.services = lib.mapAttrs(name: _: {
      serviceConfig.UMask = lib.mkForce "0002";
      unitConfig.RequiresMountsFor =
        lib.mkIf (name != "prowlarr") [ cfg.storage.dataDir ];
    }) enabled;
  };
}
