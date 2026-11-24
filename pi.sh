#!/bin/sh

set -euxo pipefail

nixos-rebuild --flake .#plan-ai-pi --build-host $(id -un)@aarch64.si.plan.ai --target-host root@plan-ai-pi.s.planai.internal --impure switch
