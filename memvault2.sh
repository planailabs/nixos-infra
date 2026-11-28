#!/bin/sh

cd "$(dirname "$(readlink -f "$0")")"

NIX_PATH=nixos-system="$PWD/flake.nix" nixos-rebuild --no-reexec --flake .#memvault2 --use-substitutes --target-host root@memvault2.s.planai.internal --impure switch
