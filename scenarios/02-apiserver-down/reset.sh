#!/usr/bin/env bash
podman exec cka-control-plane bash -c '
  rm -f /etc/kubernetes/manifests/*.bak /etc/kubernetes/manifests/*~
  cp /opt/cka-baseline/kubernetes/manifests/kube-apiserver.yaml /etc/kubernetes/manifests/kube-apiserver.yaml
'
for i in $(seq 1 40); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
