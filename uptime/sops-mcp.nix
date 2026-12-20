{ inputs, pkgs, ... }:

# sops.plan.ai: read-only MCP server over the SOPs of the knowledge base
# (git.plan.ai/plan-ai/knowledge, sops_mcp.py). The endpoint is
# https://sops.plan.ai/mcp; nginx only lets requests through that carry the
# bearer token of private/sops-mcp.nix. DNS: sops.plan.ai is a proxied CNAME to
# uptime.si.plan.ai on Cloudflare. New SOPs go live with
# `nix flake update knowledge` and a deploy.
let
  port = 7481;
  inherit (import "${inputs.self.private}/sops-mcp.nix") token;
  # Copy only what is served, not the whole knowledge base, into the store.
  script = builtins.path { path = "${inputs.knowledge}/sops_mcp.py"; name = "sops_mcp.py"; };
  sops = builtins.path { path = "${inputs.knowledge}/sops"; name = "sops"; };
in
{
  systemd.services.sops-mcp = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      SOPS_DIR = sops;
      HOME = "/var/cache/sops-mcp";
      # FastMCP answers 421 to Host headers it was not told about (a JSON list).
      FASTMCP_HTTP_ALLOWED_HOSTS = builtins.toJSON [ "sops.plan.ai" ];
      UV_CACHE_DIR = "/var/cache/sops-mcp/uv";
      # uv resolves the script's inline dependencies from PyPI on first start;
      # its own Python downloads do not run on NixOS.
      UV_PYTHON = "${pkgs.python313}/bin/python3";
      UV_PYTHON_DOWNLOADS = "never";
    };
    serviceConfig = {
      ExecStart = "${pkgs.uv}/bin/uv run --script ${script} --http ${toString port}";
      # Not DynamicUser: systemd mounts its cache directory noexec, and uv's
      # environment with its compiled wheels lives there.
      User = "sops-mcp";
      Group = "sops-mcp";
      CacheDirectory = "sops-mcp";
      Restart = "always";
      RestartSec = 5;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      PrivateDevices = true;
    };
  };

  users.users.sops-mcp = {
    isSystemUser = true;
    group = "sops-mcp";
  };
  users.groups.sops-mcp = { };

  services.nginx.virtualHosts."sops.plan.ai" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString port}";
      extraConfig = ''
        if ($http_authorization != "Bearer ${token}") {
          return 401;
        }
        # Streamable HTTP answers with event streams.
        proxy_buffering off;
        proxy_read_timeout 3600s;
      '';
    };
  };
}
