#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" NIX_SSHOPTS="-p 22222" nixos-rebuild --no-reexec --flake .#chronos --use-substitutes --target-host root@chronos.s.planai.internal --impure switch
