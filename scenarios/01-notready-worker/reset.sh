#!/usr/bin/env bash
podman exec cka-worker2 bash -c '
  cp /opt/cka-baseline/config.yaml /var/lib/kubelet/config.yaml
  systemctl enable kubelet >/dev/null 2>&1
  systemctl restart kubelet
'
kubectl wait --for=condition=Ready node/cka-worker2 --timeout=90s >/dev/null
