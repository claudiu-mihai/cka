#!/usr/bin/env bash
set -e
podman exec cka-control-plane bash -c '
  m=/etc/kubernetes/manifests/kube-scheduler.yaml
  sed -i "s#- kube-scheduler\$#- kube-schedular#" $m
  sed -i "s#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/kube-scheduler.conf#" $m
'
sleep 15
kubectl create ns pending-app
kubectl -n pending-app create deployment web --image=nginx:1.27-alpine --replicas=3
sleep 5
