#!/usr/bin/env bash
set -e
podman exec cka-control-plane bash -c '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  sed -i "s#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2380#" $m
  sed -i "s#--service-account-key-file=/etc/kubernetes/pki/sa.pub#--service-account-key-file=/etc/kubernetes/pki/sa-pub.key#" $m
'
sleep 20
