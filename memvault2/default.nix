{ config, inputs, lib, pkgs, ... }: with lib;
# memvault2: memvault protocol v2 (the `memvault2` input, branch protocol-v2).
# An incus container on atlas, public IPv4 65.21.82.173 (atlas' /29, see
# docs/subnets.md) and IPv6 2a01:4f9:1a:90eb::a:dd2 (on its incus device).
#
# - memvault node (`services.memvault`): libp2p on 4002, announced as
#   vault-internal.plan.ai (`externalAddresses`); its REST API and web UI listen on localhost only. The UI takes the MCP proxy's
#   JWT (MEMVAULT_UI_AUTH=jwt), so it is reached through the proxy's identity portals.
# - relay (`services.memvault.instances.relay`): libp2p on 4001, announced as
#   mv2-relay.plan.ai; joins the node's cluster
#   with a relay join token in /var/lib/memvault-relay-token, put there once
#   by hand (mode 0644: the relay's dynamic user reads it; it is single-use
#   and spent by the join):
#     memctl --url http://127.0.0.1:8401 \
#       --identity-dir /var/lib/memvault/identity/ui_agent token issue --role relay
#   The relay starts once the file exists. Its pages stay local.
# - MCP proxy (`services.memvault-mcp-proxy`) at vault.plan.ai, identity
#   portals at *.vault.plan.ai (one nginx vhost, one certificate for both),
#   Google sign-in for plan.ai addresses. Its connection to the node
#   (http://127.0.0.1:8401) is added in its web UI with an admin join token.
{
  imports = [
    ../modules/common.nix
    ../modules/container.nix
    "${inputs.self.private}/memvault2.nix"
  ];

  system.stateVersion = "26.11";

  nixpkgs.hostPlatform = "x86_64-linux";

  mkg.mod = {
    yggdrasil = {
      enable = true;
      port = 14466;
      peers = [ "tcp://ygg.mkg20001.io:80" "tls://ygg.mkg20001.io:443" ];
    };
  };

  # Public IPv4 from 65.21.82.168/29, which atlas routes into incusbr0.
  networking.interfaces.eth0.ipv4.addresses = [ { address = "65.21.82.173"; prefixLength = 32; } ];
  # Beats the DHCP default route (metric 1024) so outgoing IPv4 leaves from the public address.
  systemd.network.networks."40-eth0".routes = [
    { Gateway = "10.0.0.1"; PreferredSource = "65.21.82.173"; Metric = 512; }
  ];

  services.memvault = {
    enable = true;
    init = "new";
    apiPort = 8401;
    listen = [ "/ip4/0.0.0.0/tcp/4002" "/ip4/0.0.0.0/udp/4002/quic-v1" "/ip6/::/tcp/4002" "/ip6/::/udp/4002/quic-v1" ];
    externalAddresses = [ "/dns4/vault-internal.plan.ai/tcp/4002" "/dns4/vault-internal.plan.ai/udp/4002/quic-v1" ];
    openFirewall = true;
    extraEnv = {
      MEMVAULT_UI_AUTH = "jwt";
      RUST_LOG = "info";
    };
  };

  services.memvault.instances.relay = {
    init = "join";
    joinTokenFile = "/var/lib/memvault-relay-token";
    apiPort = 8402;
    listen = [ "/ip4/0.0.0.0/tcp/4001" "/ip4/0.0.0.0/udp/4001/quic-v1" "/ip6/::/tcp/4001" "/ip6/::/udp/4001/quic-v1" ];
    externalAddresses = [ "/dns4/mv2-relay.plan.ai/tcp/4001" "/dns4/mv2-relay.plan.ai/udp/4001/quic-v1" ];
    openFirewall = true;
  };
  # The relay starts once its token file is there.
  systemd.services.memvault-relay.unitConfig.ConditionPathExists = "/var/lib/memvault-relay-token";

  services.memvault-mcp-proxy = {
    enable = true;
    domain = "vault.plan.ai";
    adminEmails = [ "maciej@plan.ai" "admin@plan.ai" ];
    # secretsFile: private/memvault2.nix (cookie secret, Google client).
    nginx.useACMEHost = "vault.plan.ai";
  };

  security.acme.distributor-server = "https://acme.plan.ai";
  security.acme.certs."vault.plan.ai" = {
    domain = "vault.plan.ai";
    extraDomainNames = [ "*.vault.plan.ai" ];
    group = "nginx";
    webroot = "/var/lib/acme/acme-challenge";
  };

  networking.firewall.allowedTCPPorts = [ 80 443 ];

  networking.hostName = "memvault2";
}
