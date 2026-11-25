{ config, lib, ... }:
let
  cfg = config.media-server;
  servicesToConfine = lib.filterAttrs (_: s: s.enable && s.vpn) cfg.services;
in {
  config = lib.mkMerge [
    {
      assertions = [{
        assertion = servicesToConfine == {} || (cfg.enable && cfg.vpn.enable);
        message = "media-server: ${lib.concatStringsSep ", " (lib.attrNames servicesToConfine)} "
          + "set vpn = true, but media-server.vpn.enable is false. "
          + "They would run outside the VPN.";
      }];
    }

    (lib.mkIf (cfg.enable && cfg.vpn.enable) {
      vpnNamespaces.wg = {
        enable = true;
        wireguardConfigFile = cfg.vpn.wgConfigFile;
        allowedIngress = cfg.vpn.allowedIngress;
        portMappings = lib.mapAttrsToList (_: s: { from = s.port; to = s.port; }) servicesToConfine;
      };

      systemd.services = lib.mapAttrs (_: _: {
        vpnConfinement = { 
          enable = true; 
          vpnNamespace = "wg"; };
      }) servicesToConfine;
    })
  ];
}
