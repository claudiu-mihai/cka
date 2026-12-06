#!/usr/bin/env bash
podman exec cka-worker2 bash -c 'grep -l "static-web" /etc/kubernetes/manifests/* 2>/dev/null | xargs -r rm -f'
rm -rf "$LAB_DIR/work/21-static-pod"
exit 0
