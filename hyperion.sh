#!/bin/sh

nixos-rebuild --flake .#hyperion --use-substitutes --target-host root@hyperion.s.planai.internal --impure boot
