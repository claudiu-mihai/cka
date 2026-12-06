#!/usr/bin/env bash
set -e
kubectl create ns legacy-app
kubectl -n legacy-app create configmap app-config --from-literal=version=1.0
podman exec cka-control-plane bash -c '
  mkdir -p /opt/cka && rm -f /opt/cka/*.db
  etcdctl --endpoints=https://127.0.0.1:2379 \
    --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
    snapshot save /opt/cka/legacy.db >/dev/null
'
kubectl delete ns legacy-app
