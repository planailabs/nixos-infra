{
  description = "plan ai infra";

  inputs = {
    nixpkgs.url = "https://git.plan.ai/plan-ai/nixpkgs/-/jobs/artifacts/plan-ai/raw/nixpkgs.tar.xz?job=build_x86_64-linux";
    hardware.url = "github:nixos/nixos-hardware";
    mkg-mod.url = "github:mkg20001/mkg-mod/master";
    mkg-mod.inputs.nixpkgs.follows = "nixpkgs";
    xnix.url = "git+https://git.xeredo.it/xeredo/xnix.git";
    xnix.inputs.nixpkgs.follows = "nixpkgs";
    acme-distributor.url = "github:mkg20001/acme-distributor";
    acme-distributor.inputs.nixpkgs.follows = "nixpkgs";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    xzar.url = "github:mkg20001/xzar";
    xzar.inputs.nixpkgs.follows = "nixpkgs";
    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
    mac-mgmt.url = "git+ssh://git@git.plan.ai/plan-ai/mac-mgmt";
    mac-mgmt.inputs.nixpkgs.follows = "nixpkgs";
    mac-mgmt.inputs.rust-overlay.follows = "rust-overlay";
    harbor.url = "git+ssh://git@git.plan.ai/plan-ai/harbor";
    harbor.inputs.nixpkgs.follows = "nixpkgs";
    harbor.inputs.rust-overlay.follows = "rust-overlay";
    # Its own nixpkgs (no follows): the chat UI's pnpm-deps hash only holds
    # with the pnpm its flake pins. common/ is a submodule.
    plan-ai-chat.url = "git+ssh://git@git.plan.ai/plan-ai/chat?submodules=1";
    # The cloud console, for the fleet's image registry — cloud-images serves
    # the simplestreams tree the regions pull from.
    boat.url = "git+ssh://git@git.plan.ai/plan-ai/boat?submodules=1";
    boat.inputs.nixpkgs.follows = "nixpkgs";
    boat.inputs.rust-overlay.follows = "rust-overlay";
    boat.inputs.flake-utils.follows = "flake-utils";
    knowledge.url = "git+ssh://git@git.plan.ai/plan-ai/knowledge";
    knowledge.flake = false;
    plan-ai-cloud.url = "git+ssh://git@git.plan.ai/plan-ai/cloud?submodules=1";
    plan-ai-cloud.inputs.nixpkgs.follows = "nixpkgs";
    plan-ai-cloud.inputs.rust-overlay.follows = "rust-overlay";
    # iDRAC console (power, KVM, Ctrl-Alt-Del) behind plan-ai-auth.
    redream.url = "git+ssh://git@git.plan.ai/plan-ai/redream?submodules=1";
    redream.inputs.nixpkgs.follows = "nixpkgs";
    redream.inputs.flake-utils.follows = "flake-utils";
    hugger.url = "git+https://git.plan.ai/plan-ai/hugger";
    hugger.inputs.nixpkgs.follows = "nixpkgs";
    hugger.inputs.flake-utils.follows = "flake-utils";
    # Full flake: we consume its nixosModules.rustnmap-api (the REST scan
    # server) and its nix/rustnmap.nix package. Inputs follow ours so there's
    # no second nixpkgs. Single source of truth for the rustnmap package and
    # its service module, shared with the securitybird repo.
    securitybird.url = "git+ssh://git@git.plan.ai/plan-ai/securitybird";
    securitybird.inputs.nixpkgs.follows = "nixpkgs";
    securitybird.inputs.rust-overlay.follows = "rust-overlay";
    securitybird.inputs.flake-utils.follows = "flake-utils";
    memvault.url = "git+https://git.plan.ai/plan-ai/memvault?submodules=1";
    memvault.inputs.nixpkgs.follows = "nixpkgs";
    memvault.inputs.rust-overlay.follows = "rust-overlay";
    memvault.inputs.flake-utils.follows = "flake-utils";
    memvault.inputs.xzar.follows = "xzar";
    memvault.inputs.gitlab-incus-image.follows = "gitlab-incus-image";
    # memvault protocol v2 (branch protocol-v2), for memvault2.
    memvault2.url = "git+https://git.plan.ai/plan-ai/memvault?ref=protocol-v2&submodules=1";
    memvault2.inputs.nixpkgs.follows = "nixpkgs";
    memvault2.inputs.rust-overlay.follows = "rust-overlay";
    memvault2.inputs.flake-utils.follows = "flake-utils";
    memvault2.inputs.xzar.follows = "xzar";
    memvault2.inputs.gitlab-incus-image.follows = "gitlab-incus-image";
    # Deliberately NOT following our nixpkgs. hippocampus builds its generating
    # backend against torch, and only the nixpkgs it pins has that closure on
    # cache.nixos.org -- following ours would mean compiling torch (and magma,
    # triton, nccl) on the deploy host. ?submodules=1 because the flake's
    # `datasets` output is the data/ submodule.
    hippocampus.url = "git+ssh://git@git.plan.ai/plan-ai/hippocampus?submodules=1&lfs=1";
    ghgl-sync.url = "git+ssh://git@git.plan.ai/plan-ai/ghgl-sync";
    ghgl-sync.inputs.nixpkgs.follows = "nixpkgs";
    ghgl-sync.inputs.flake-utils.follows = "flake-utils";
    ghgl-sync.inputs.rust-overlay.follows = "rust-overlay";
    wg-vpng.url = "git+ssh://git@git.plan.ai/plan-ai/wg-vpng";
    wg-vpng.inputs.nixpkgs.follows = "nixpkgs";
    wg-vpng.inputs.rust-overlay.follows = "rust-overlay";
    wg-vpng.inputs.flake-utils.follows = "flake-utils";
    wg-vpng.inputs.xzar.follows = "xzar";
    wg-vpng.inputs.gitlab-incus-image.follows = "gitlab-incus-image";
    common.url = "github:mgit-at/nixos-common";
    common.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
    gitlab-incus-image.url = "git+https://git.mkg20001.io/mkg20001/gitlab-incus-image.git";
    gitlab-nix-ci.url = "git+https://git.mkg20001.io/mkg20001/gitlab-nix-ci.git";
    gitlab-nix-ci.inputs.nixpkgs.follows = "nixpkgs";
    gitlab-nix-ci.inputs.gitlab-incus-image.follows = "gitlab-incus-image";
 };

  outputs = {
    self,
    nixpkgs,
    mkg-mod,
    xnix,
    acme-distributor,
    disko,
    xzar,
    rust-overlay,
    mac-mgmt,
    harbor,
    plan-ai-chat,
    memvault,
    common,
    home-manager,
    flake-utils,
    ...
  } @ inputs: let
    inherit (self) outputs;
  in {
    private = import ./private.nix;

    overlays.default = import ./pkgs/overlay.nix;
  } // flake-utils.lib.eachDefaultSystem (system: let
    pkgs = import nixpkgs {
      inherit system;
      overlays = [ (import ./pkgs/overlay.nix) ];
      config.allowUnfree = true;
    };
  in {
    packages = {
      inherit (pkgs) cozempic obsidian-mcp-server obsidian-local-rest-api-plugin;
    } // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") inputs.gitlab-nix-ci.packages.x86_64-linux;
    checks = nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
      # ansible/zitadel's playbooks against a Zitadel in a VM
      zitadel-ansible = import ./ansible/zitadel/test.nix { inherit pkgs; };
    };
  }) // {

    # NixOS configuration entrypoint
    # Available through 'nixos-rebuild --flake .#your-hostname'
    nixosConfigurations = {
      plan-ai-pi = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          ./pi
          /* "${xnix}/defaults/hosted/base-backup.nix"
          "${xnix}/modules/admin/backup.nix" */
          # modules/common.nix puts cozempic (and the other overlay packages) in
          # environment.systemPackages, so this config needs the overlay too.
          { nixpkgs.overlays = [
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      odysseus = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          disko.nixosModules.disko
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          mac-mgmt.nixosModules.daemon
          mac-mgmt.nixosModules.nix-driver-sync
          ./odysseus
          { nixpkgs.overlays = [
            (import ./pkgs/overlay.nix)
            mac-mgmt.overlays.default
          ]; }
        ];
      };

      atlas = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          disko.nixosModules.disko
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.wg-vpng.nixosModules.wg-vpng-node
          ./atlas
          { nixpkgs.overlays = [
            inputs.wg-vpng.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      hyperion = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          disko.nixosModules.disko
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.gitlab-nix-ci.nixosModules.gitlab-nix-ci
          ./hyperion
          { nixpkgs.overlays = [
            inputs.gitlab-incus-image.overlay
            inputs.gitlab-nix-ci.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      chronos = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          ./chronos
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      deploy = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          mac-mgmt.nixosModules.daemon
          ./deploy
          { nixpkgs.overlays = [
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      aarch64-builder = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          ./aarch64-builder
          { nixpkgs.overlays = [
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      logos = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          acme-distributor.nixosModules.acme-distributor
          xzar.nixosModules.xzar
          mac-mgmt.nixosModules.default
          mac-mgmt.nixosModules.runner
          plan-ai-chat.nixosModules.default
          memvault.nixosModules.default
          inputs.ghgl-sync.nixosModules.default
          inputs.wg-vpng.nixosModules.default
          inputs.plan-ai-cloud.nixosModules.plan-ai-cloud
          ./logos
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            xzar.overlays.default
            acme-distributor.overlays.default
            plan-ai-chat.overlays.default
            mac-mgmt.overlays.default
            memvault.overlays.default
            inputs.wg-vpng.overlays.default
            inputs.plan-ai-cloud.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      memvault2 = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.memvault2.nixosModules.default
          inputs.memvault2.nixosModules.memvault-mcp-proxy
          ./memvault2
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            inputs.memvault2.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      hugger = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.hugger.nixosModules.default
          ./hugger
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      hugger-amo = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.hugger.nixosModules.default
          ./hugger-amo
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      sccache = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          acme-distributor.nixosModules.acme-shim
          ./sccache
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      hugger-hetzner = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.hugger.nixosModules.default
          ./hugger-hetzner
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      redream = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.redream.nixosModules.default
          ./redream
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      codex = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          ./codex
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      hippocampus = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          inputs.hippocampus.nixosModules.default
          ./hippocampus
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      relay = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          mac-mgmt.nixosModules.relay
          ./relay
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            mac-mgmt.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      peira = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          xzar.nixosModules.xzar
          mac-mgmt.nixosModules.default
          ./peira
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            xzar.overlays.default
            acme-distributor.overlays.default
            mac-mgmt.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      peira-relay = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          mac-mgmt.nixosModules.relay
          ./peira-relay
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            mac-mgmt.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      # webapp.agency: Zitadel, cloud console and chat (webapp/), and its
      # Harbor (webapp-harbor/). incus containers on atlas.
      webapp = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          acme-distributor.nixosModules.acme-shim
          plan-ai-chat.nixosModules.default
          inputs.plan-ai-cloud.nixosModules.plan-ai-cloud
          ./webapp
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            plan-ai-chat.overlays.default
            inputs.plan-ai-cloud.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      webapp-harbor = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          harbor.nixosModules.harbor
          ./webapp-harbor
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            harbor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      harbor = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          harbor.nixosModules.harbor
          ./harbor
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            harbor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      metis = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        # > Our main nixos configuration file <
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          xzar.nixosModules.xzar
          mac-mgmt.nixosModules.default
          ./metis
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            xzar.overlays.default
            acme-distributor.overlays.default
            mac-mgmt.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      obsidian = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          home-manager.nixosModules.home-manager
          ./obsidian
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      charon = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          ./charon
          { nixpkgs.overlays = [
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      uptime = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          inputs.boat.nixosModules.boat
          ./uptime
          { nixpkgs.overlays = [
            inputs.boat.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      cloud-images = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          ./cloud-images
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      scanner = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          disko.nixosModules.disko
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          ./scanner
          { nixpkgs.overlays = [
            acme-distributor.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };

      mmrcd = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs;};
        modules = [
          mkg-mod.nixosModules.yggdrasil
          acme-distributor.nixosModules.acme-shim
          mac-mgmt.nixosModules.mmrcd
          ./mmrcd
          { nixpkgs.overlays = [
            rust-overlay.overlays.default
            acme-distributor.overlays.default
            mac-mgmt.overlays.default
            (import ./pkgs/overlay.nix)
          ]; }
        ];
      };
    };
  };
}
