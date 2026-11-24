#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#harbor --use-substitutes --target-host root@harbor.s.planai.internal --impure switch
