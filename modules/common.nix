{ inputs, config, pkgs, lib, ... }:

with lib;

{
  imports = [
    ./vm-fix.nix
    ./restic-backups.nix
    ./ansible-host.nix
    ./mesh.nix
  ];

  # hack: is broken
  # services.logrotate.checkConfig = false;

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # rustnmap (CLI + rustnmap-api-server) is defined once, in the
      # securitybird repo, and callPackage'd here against this flake's nixpkgs
      # so the two repos never drift and there's no nixpkgs duplication. This
      # is the same package the securitybird rustnmap-api module runs on the
      # scanner host (passed in via services.rustnmap-api.package). Bumping the
      # fork is a one-file change in securitybird plus `nix flake update
      # securitybird` here.
      (final: prev: {
        rustnmap = prev.callPackage "${inputs.securitybird}/nix/rustnmap.nix" { };
      })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;

      /* problems.matchers = [
        {
          kind = "maintainerless";
          handler = "warn";
        }
      ]; */
    };
  };

  users.users = {
    root = {
      openssh.authorizedKeys.keys = [
        # mkg
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIBBEhZ7sLQCNZXBunHMxEDS2Niy3wpnHgUPDBCNeKew maciej@mkg-razer"
        # sebfried
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJDZOo2bcD9nCYzO1F8k4irkpfYxBtFkp+XzItrgQ9n6 gitlab"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO0lbtC49VLxNoHbBOSxadGIfXsMinUyXuaIqgDfzFAT git.plan.ai"
        # alberto
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKJFHNMyr+Ny78rEkBJU13SczCGrNAZTH/QpOctaDinp alberto@plan.ai"
        # sysadmin bot
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICTSrNdtjar9uZ8BPHQ0DFU4GVfrvZQJnVduLgE0ATfT mac-mgmt@deploy"
        # lenard
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBW7ep4Xt7PaWVoAKN2IggZiS6zAmqU2GLC7ZCB/f6Vn lenny@phantom"
        # loreno
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEnF5ZgwSXvWSz116RYt5otf2TNVeCKrBMn+/DtWbQKl loreno@plan.ai"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILHfeMXlLMTKKaOxFUiHOVPt2ouXeX92p6NeBk77HEQg"
      ];
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Vienna";

  # Configure keymap in X11
  services.xserver.xkb.layout = "de";

  # This setups a SSH server. Very important if you're setting up a headless system.
  # Feel free to remove if you don't need it.
  services.openssh = {
    enable = true;
    settings = {
      # Forbid root login through SSH.
      PermitRootLogin = mkForce "without-password";
      # Use keys only. Remove if you want to SSH using password (not recommended)
      PasswordAuthentication = mkForce false;
      Macs = [
        "hmac-sha2-512-etm@openssh.com" "hmac-sha2-256-etm@openssh.com" "umac-128-etm@openssh.com"
        # cloudflared (browser SSH via the .s.plan.ai apps) offers only these; unused with AEAD ciphers anyway
        "hmac-sha2-512" "hmac-sha2-256"
      ];
      # Short-lived certificates from Cloudflare Access for Infrastructure (gateway_ca, id 4fd61107-121d-4101-91ba-8b9dd950ad9a)
      TrustedUserCAKeys = "/etc/ssh/cloudflare-ca.pub";
    };
  };

  environment.etc."ssh/cloudflare-ca.pub".text = ''
    ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBAiR/IuiJj2ZBhBraRKjVH5oc21AT1nu2aUUnaxMl2wcFCqOarSouKFp/rfWZdXUDnFwQR/RGPRn8AWi79q1KSs= open-ssh-ca@cloudflareaccess.org
  '';

  # Disable sudo as we use root ssh authentication only
  security.sudo.enable = false;
  # Disable su going root
  # FIXME: breaks reloading user units for root
  # security.pam.services.su.rootOK = mkForce false;

  # This will add each flake input as a registry
  # To make nix3 commands consistent with your flake
  # nix.registry = (lib.mapAttrs (_: flake: {inherit flake;})) ((lib.filterAttrs (_: lib.isType "flake")) inputs);

  # This will additionally add your inputs to the system's legacy channels
  # Making legacy nix commands consistent as well, awesome!
  /* nix.nixPath = ["/etc/nix/path"];
  environment.etc =
    lib.mapAttrs'
    (name: value: {
      name = "nix/path/${name}";
      value.source = value.flake;
    })
    config.nix.registry; */

  nix.settings = {
    # Enable flakes and new 'nix' command
    # A list: nixpkgs' `nix.settings` freeform type is `attrsOf (either atom
    # (listOf atom))`, and stringified freeform values are written as one
    # config key, which nix rejects until 2.35pre. Same value as before.
    experimental-features = [ "nix-command" "flakes" ];
    # Deduplicate and optimize nix store
    auto-optimise-store = true;
    # Binary caches
    substituters = [
      "https://cache.nixos.org/"
      "https://xzar.plan.ai/"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "xzar.plan.ai:KUE66pjr6UX5HHCn9kedN1DJ2J5nSlBrKmE7tUjXewE="
    ];
  };

  nix.channel.enable = false;

  nix.gc.automatic = true;
  nix.gc.options = "--delete-older-than 14d";

  # testing future stuff
  networking.useNetworkd = true;
  networking.nftables.enable = true;

  programs.git.enable = true;

  environment.systemPackages = with pkgs; [
    dool
    tcpdump
    nload
    unzip
    wget
    nethogs
    iptraf-ng
    claude-code
    cozempic
    opencode
    neovim
    rsync
    rustnmap
  ];

  programs.screen = {
    enable = true;
    screenrc = ''
      defscrollback 10000
      startup_message off
    '';
  };

  programs.htop = {
    enable = true;
    settings = {
      hide_userland_threads = true;
    };
  };

  programs.mtr.enable = true;

  services.prometheus.exporters.node = {
    enable = true;
    enabledCollectors = [ "systemd" ];
    openFirewall = false;
  };

  # sshd only from the mesh, mkg's networks and uptime (cloudflared there serves the .s.plan.ai SSH apps
  # via the hosts' public addresses). Only sshd's own ports: chronos's GitLab SSH on 22 stays public.
  services.openssh.openFirewall = false;
  networking.firewall.extraInputRules = let
    ports = concatMapStringsSep ", " toString config.services.openssh.ports;
  in ''
    # Allow logos (over yggdrasil) to scrape metrics on ports 9000-9999
    ip6 saddr ${(import ./yggdrasil-ips.nix).logos} tcp dport 9000-9999 accept
    ip saddr { 10.99.0.0/16 comment "vpnv4", 168.119.72.237 comment "mkgv4", 193.33.150.113 comment "mkgff", 178.105.253.137 comment "uptimev4" } tcp dport { ${ports} } accept
    ip6 saddr { ${config.planai.mesh.ula}::/48 comment "vpnv6", 2a01:4f8:242:1ae1::/64 comment "mkgv6", 2a01:4f8:242:ea00::/56 comment "mkgv62", 2a01:4f8:c015:9181::/64 comment "uptimev6" } tcp dport { ${ports} } accept
  '';

  # Every Incus host (hyperion, atlas, odysseus, deploy, pi): `incus publish` and
  # `incus image import` leave an image behind that no alias points at, and
  # nothing ever refers to it again — instances keep their own filesystem copy.
  systemd.services.prune-incus-images = mkIf config.virtualisation.incus.enable {
    description = "Delete Incus images no alias points at";
    startAt = "hourly";
    path = with pkgs; [ incus jq bash coreutils ];
    serviceConfig.Type = "oneshot";
    script = "bash ${../prune-incus-images.sh}";
  };
}

