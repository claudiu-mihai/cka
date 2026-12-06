#!/usr/bin/env bash
podman exec cka-control-plane bash -c '
  rm -f /etc/kubernetes/manifests/*.bak /etc/kubernetes/manifests/*~
  cp /opt/cka-baseline/kubernetes/manifests/kube-controller-manager.yaml /etc/kubernetes/manifests/kube-controller-manager.yaml
'
kubectl delete ns cm-lab --ignore-not-found
rm -rf "$LAB_DIR/work/29-controller-manager"
sleep 10
for i in $(seq 1 30); do
  [ "$(kubectl -n kube-system get pod kube-controller-manager-cka-control-plane -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" = True ] && break
  sleep 3
done
exit 0
