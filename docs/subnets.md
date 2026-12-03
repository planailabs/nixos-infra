# Subnets

Additional IPv4 subnets and who uses each address.

## 65.21.82.168/29 (atlas)

Hetzner subnet routed to atlas' main IP 65.108.140.241. Atlas routes it into
incusbr0, a setting on atlas only, not in this repo:
`incus network set incusbr0 ipv4.routes=65.21.82.168/29`. A container takes its
address as a /32 on eth0, plus a route via 10.0.0.1 (metric 512) with the
address as source; see `webapp/default.nix`. All eight addresses are usable.

| Address      | Used by          | Config                                              |
|--------------|------------------|-----------------------------------------------------|
| 65.21.82.168 | free             |                                                     |
| 65.21.82.169 | webapp           | `webapp/default.nix`                                |
| 65.21.82.170 | webapp-harbor    | `webapp-harbor/default.nix`                         |
| 65.21.82.171 | webapp-converter | astro-converter: `nix/hosts/webapp-converter.nix`   |
| 65.21.82.172 | codex            | `codex/default.nix` (committed, not yet deployed)   |
| 65.21.82.173 | memvault2        | `memvault2/default.nix`                             |
| 65.21.82.174 | freenet-prod-mkg | Freenet gateway: free-network/nixos-infra `hosts/freenet-prod-mkg` |
| 65.21.82.175 | free             |                                                     |
