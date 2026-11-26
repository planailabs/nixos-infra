{ config, pkgs, lib, ... }:

with lib;

let
  h = a: a // {
    enableACME = true;
    forceSSL = true;
  };

  # The write plane is the whole mutating surface, not just uploads: can_write
  # is estate-wide, so the same token also abandons pins and an admin token
  # mints tokens. See logos/nginx.nix for the rationale and the evidence.
  ciWriteOnly = {
    proxyPass = "http://localhost:17788";
    extraConfig = ''
      allow 2a01:4f8:c012:2caf::/64;
      deny all;
    '';
  };

  # Every method but GET/HEAD is write-plane (a location matches paths only,
  # so routes like DELETE /pins/<id> cannot be listed individually); /admin is
  # denied wholesale. Reads stay public — see logos/nginx.nix.
  ciWriteMethods = ''
    limit_except GET HEAD {
      allow 2a01:4f8:c012:2caf::/64;
      deny all;
    }
  '';
in
{
  imports = [ ../modules/nginx-security-headers.nix ];

  services.nginx.enable = true;

  services.nginx.enableReload = true;
  services.nginx.recommendedBrotliSettings = true;
  services.nginx.recommendedGzipSettings = true;
  services.nginx.recommendedOptimisation = true;
  services.nginx.recommendedProxySettings = true;
  services.nginx.recommendedTlsSettings = true;

  networking.firewall.allowedTCPPorts = [ 80 443 ];

  services.nginx.virtualHosts = {
    "xzar.peira.plan.ai" = h {
      locations."/" = {
        proxyPass = "http://localhost:17788/";
        extraConfig = ciWriteMethods;
      };
      locations."= /uploadNar" = ciWriteOnly;
      locations."= /lock/request" = ciWriteOnly;
      locations."= /lock/extend" = ciWriteOnly;
      locations."= /lock/clear" = ciWriteOnly;
      locations."= /finalizePin" = ciWriteOnly;
      locations."= /check" = ciWriteOnly;
      # Reads as well as writes: nothing outside the prefix lists users/tokens.
      locations."/admin/" = ciWriteOnly;
      extraConfig = ''
        client_max_body_size 10g;
        proxy_read_timeout 3600;
        proxy_send_timeout 3600;
        proxy_connect_timeout 3600;
      '';
    };

    "api.peira.plan.ai" = h {
      locations."/" = {
        proxyPass = "http://localhost:7378/";
      };
      extraConfig = ''
        proxy_read_timeout 60;
        proxy_send_timeout 60;
        proxy_connect_timeout 60;
      '';
    };

    "mgmt.peira.plan.ai" = h {
      locations."/" = {
        proxyPass = "http://localhost:7377/";
        proxyWebsockets = true;
      };
      locations."/daemon/" = {
        proxyPass = "http://localhost:7378/";
      };
      extraConfig = ''
        proxy_read_timeout 60;
        proxy_send_timeout 60;
        proxy_connect_timeout 60;
      '';
    };
  };
}
