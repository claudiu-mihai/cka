#!/usr/bin/env bash
podman exec cka-control-plane bash -c '
  rm -f /etc/kubernetes/manifests/*.bak /etc/kubernetes/manifests/*~
  cp /opt/cka-baseline/kubernetes/manifests/kube-scheduler.yaml /etc/kubernetes/manifests/kube-scheduler.yaml
'
kubectl delete ns pending-app --ignore-not-found
for i in $(seq 1 30); do
  [ "$(kubectl -n kube-system get pod kube-scheduler-cka-control-plane -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" = True ] && break
  sleep 3
done
exit 0
