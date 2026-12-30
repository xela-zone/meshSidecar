{lib}: {
  getEffectivePorts = services: let
    mkPorts = bridgeIp:
      lib.mapAttrs (_: service: let
        explicitPorts = service.ports;
        has443 = builtins.any (p: p.port == 443 && (p.setPath or null) == null) explicitPorts;
        legacyPort = lib.optional (service.servePort != null && service.exposeType != "client" && !has443) {
          port = 443;
          targetPort = service.servePort;
          type = service.exposeType;
          setPath = null;
          target = null;
        };
        combined = explicitPorts ++ legacyPort;
      in
        map (p: let
          tPort =
            if p.targetPort != null
            then p.targetPort
            else p.port;
          defaultTarget =
            if service.proxyOnly && bridgeIp != null && lib.elem p.type ["serve" "funnel" "http"]
            then "http://${bridgeIp}:${toString tPort}"
            else null;
        in {
          port = p.port;
          targetPort = tPort;
          type = p.type;
          setPath = p.setPath or null;
          target =
            if (p.target or null) != null
            then p.target
            else defaultTarget;
        })
        combined)
      services;
  in
    mkPorts;

  getMeshNames = services:
    lib.mapAttrs (k: v:
      if v.meshName != null
      then v.meshName
      else k)
    services;

  getEnableSSH = services: lib.mapAttrs (_: v: v.enableSSH) services;

  getExtraUpFlags = services: lib.mapAttrs (_: v: v.extraUpFlags) services;
}
