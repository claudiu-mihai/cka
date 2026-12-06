#!/usr/bin/env bash
set -e
podman exec cka-worker bash -c '
  d=/etc/systemd/system/kubelet.service.d/10-kubeadm.conf
  [ -f /opt/cka-baseline/10-kubeadm.conf ] || cp $d /opt/cka-baseline/10-kubeadm.conf
  sed -i "s#^ExecStart=/usr/bin/kubelet #ExecStart=/usr/local/bin/kubelet #" $d
  sed -i "s#server: https://cka-control-plane:6443#server: https://cka-control-plane:6334#" /etc/kubernetes/kubelet.conf
  systemctl daemon-reload
  systemctl restart kubelet || true
'
for i in $(seq 1 30); do
  kubectl get node cka-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' | grep -qv True && break
  sleep 3
done
