{
  config,
  lib,
  ...
}: let
  cfg = config.services.meshSidecar;

  providerService = "tailscale@%N.service";

  serviceOverrides =
    lib.mapAttrs (serviceName: serviceConfig: {
      bindsTo = [providerService];
      requires = [providerService];
      after = [providerService];
      unitConfig.JoinsNamespaceOf = providerService;
      # doesn't change based on mesh provider
      serviceConfig.PrivateNetwork = lib.mkForce true;
      serviceConfig.BindPaths = ["/etc/netns/%N/resolv.conf:/etc/resolv.conf"];
    })
    cfg.services;
in {
  config = lib.mkIf cfg.enable {
    systemd.services = serviceOverrides;
  };
}
