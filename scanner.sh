#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#scanner --use-substitutes --target-host root@scanner.s.planai.internal --impure switch
