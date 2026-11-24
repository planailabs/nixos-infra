#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#uptime --use-substitutes --target-host root@uptime.s.planai.internal --impure switch
