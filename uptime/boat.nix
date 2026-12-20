{ inputs, ... }:

# boat.plan.ai: uptime monitoring where services are linked to the files that
# define them (git.plan.ai/plan-ai/boat). Sign-in (Google, plan.ai accounts),
# the cookie secret and the inference key are in private/boat.nix. DNS:
# boat.plan.ai is a proxied CNAME to uptime.si.plan.ai on Cloudflare.
{
  imports = [ "${inputs.self.private}/boat.nix" ];

  services.boat = {
    enable = true;
    settings = {
      web.port = 7480;

      auth = {
        external_url = "https://boat.plan.ai";
        admin_emails = [ "maciej@plan.ai" ];
      };
      accounts.admin_emails = [ "maciej@plan.ai" ];

      # SaaS: the server probe only reaches public addresses; private
      # networks are probed by boat-agents running there.
      probe.allow_private_targets = false;
      sources.poll_minutes = 15;

      # AI extraction through codex's LiteLLM (virtual key "boat"); the chat
      # sidebar itself stays off.
      chat.enabled = false;
      ai = {
        enabled = true;
        provider = "plan-ai";
        model = "deepseek-flash-fast";
      };
    };
  };

  services.nginx.virtualHosts."boat.plan.ai" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:7480/";
      proxyWebsockets = true;
      # The chat sidebar and long polls are event streams.
      extraConfig = ''
        proxy_buffering off;
        proxy_read_timeout 3600s;
      '';
    };
  };
}
