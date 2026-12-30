{
  config,
  lib,
  ...
}: let
  cfg = config.services.meshSidecar;

  providerService = "tailscale@%N.service";

  wrappedServices = lib.filterAttrs (_: serviceConfig: !serviceConfig.proxyOnly) cfg.services;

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
    wrappedServices;
in {
  config = lib.mkIf cfg.enable {
    systemd.services = serviceOverrides;
  };
}
