#!/usr/bin/env bash
# Șterge clusterul kind "cka". Cu --stop oprește și mașina podman "cka".
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/env.sh"
kind delete cluster --name cka --kubeconfig "$KUBECONFIG"
[ "${1:-}" = "--stop" ] && podman machine stop cka
exit 0
