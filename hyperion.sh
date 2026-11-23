#!/bin/sh

nixos-rebuild --flake .#hyperion --use-substitutes --target-host root@hyperion.si.plan.ai --impure boot
