#!/usr/bin/env bash
for n in cka-control-plane cka-worker cka-worker2; do
  podman exec "$n" bash -c 'grep -l "static-web" /etc/kubernetes/manifests/* 2>/dev/null | xargs -r rm -f'
done
rm -rf "$LAB_DIR/work/21-static-pod"
exit 0
