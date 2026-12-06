#!/usr/bin/env bash
set -e
podman exec cka-worker2 bash -c '
  sed -i "s#clientCAFile: .*#clientCAFile: /etc/kubernetes/pki/ca-cert.crt#" /var/lib/kubelet/config.yaml
  systemctl disable kubelet >/dev/null 2>&1
  systemctl restart kubelet || true
  systemctl stop kubelet
'
# așteaptă să apară NotReady (node-monitor-grace-period ~40s)
for i in $(seq 1 30); do
  kubectl get node cka-worker2 -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' | grep -qv True && break
  sleep 3
done
