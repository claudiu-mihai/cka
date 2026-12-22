#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/$SCENARIO"
kubectl -n kube-system get cm kube-proxy -o yaml \
  | sed 's#kubeconfig: /var/lib/kube-proxy/kubeconfig.conf#kubeconfig: /var/lib/kube-proxy/kubeconfig.yaml#' \
  | kubectl apply -f - >/dev/null
kubectl -n kube-system delete pod -l k8s-app=kube-proxy --wait=true >/dev/null
sleep 10
kubectl create ns edge
kubectl -n edge create deployment echo --image=nginx:1.27-alpine --replicas=2 --port=80
kubectl -n edge expose deployment echo --port=80
kubectl -n edge rollout status deploy echo --timeout=120s
