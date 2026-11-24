#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#odysseus --use-substitutes --target-host root@odysseus.s.planai.internal --impure boot
