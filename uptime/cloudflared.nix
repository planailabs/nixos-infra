{ inputs, pkgs, ... }: {
  imports = [ "${inputs.self.private}/uptime.nix" ];

  # Token-based tunnel; ingress rules are managed in the Cloudflare dashboard.
  systemd.services.cloudflared = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run";
      EnvironmentFile = "/etc/cloudflared.env";
      DynamicUser = true;
      Restart = "always";
      RestartSec = 5;
    };
  };
}
