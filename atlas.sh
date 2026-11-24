#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#atlas --use-substitutes --target-host root@atlas.s.planai.internal --impure boot
