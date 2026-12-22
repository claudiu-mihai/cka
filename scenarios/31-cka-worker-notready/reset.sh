#!/usr/bin/env bash
podman exec cka-worker bash -c '
  [ -f /opt/cka-baseline/10-kubeadm.conf ] && cp /opt/cka-baseline/10-kubeadm.conf /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
  cp /opt/cka-baseline/kubernetes/kubelet.conf /etc/kubernetes/kubelet.conf
  systemctl daemon-reload
  systemctl enable kubelet >/dev/null 2>&1
  systemctl restart kubelet
'
kubectl wait --for=condition=Ready node/cka-worker --timeout=90s >/dev/null
exit 0
