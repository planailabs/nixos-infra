{ inputs, lib, ... }: with lib; {
  # webapp.agency: its own Zitadel (id.webapp.agency), cloud console
  # (cms.webapp.agency) and chat (agent.webapp.agency), on logos' pattern.
  # Its Harbor is webapp-harbor. An incus container on atlas: eth0's IPv6
  # address is set on the incus device (README), there is no public0. Its
  # public IPv4 is from 65.21.82.168/29, which atlas routes into incusbr0
  # (incus network set incusbr0 ipv4.routes=65.21.82.168/29).
  # No ../modules/postgres-upgrade.nix: it migrates an existing 17 cluster, and
  # its ReadWritePaths on the missing 17 directory keeps Postgres from starting.
  imports = [
    ../modules/common.nix
    ../modules/container.nix
    "${inputs.self.private}/webapp.nix"
    ./zitadel.nix
    ./cloud.nix
    ./chat.nix
  ];

  system.stateVersion = "26.11";
  nixpkgs.hostPlatform = "x86_64-linux";
  networking.hostName = "webapp";

  networking.interfaces.eth0.ipv4.addresses = [ { address = "65.21.82.169"; prefixLength = 32; } ];
  # Beats the DHCP default route (metric 1024) so outgoing IPv4 leaves from the public address.
  systemd.network.networks."40-eth0".routes = [
    { Gateway = "10.0.0.1"; PreferredSource = "65.21.82.169"; Metric = 512; }
  ];

  services.nginx = {
    enable = true;
    enableReload = true;
    recommendedGzipSettings = true;
    recommendedOptimisation = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
  };
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  # Certificates from logos' acme-distributor (its "webapp" entry,
  # *.webapp.agency over Cloudflare DNS); the token is in private/webapp.nix.
  security.acme.distributor-server = "https://acme.plan.ai";

  services.zitadel.enable = true;
}
