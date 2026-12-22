#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/03-cluster-dns-broken" "$LAB_DIR/.state"
kubectl -n kube-system get deploy coredns -o jsonpath='{.spec.template.spec.containers[0].image}' >"$LAB_DIR/.state/coredns.image"
kubectl -n kube-system get cm coredns -o yaml >"$LAB_DIR/.state/coredns.cm.yaml"

kubectl create ns dns-test
kubectl -n dns-test create deploy web --image=nginx:1.27-alpine
kubectl -n dns-test expose deploy web --port 80

kubectl -n kube-system get cm coredns -o yaml \
  | sed 's/kubernetes cluster.local/kubernetes cluster.locl/' | kubectl replace -f -
kubectl -n kube-system set image deploy/coredns coredns="$(sed 's/:[^:]*$/:v1.13.99/' "$LAB_DIR/.state/coredns.image")"
sleep 10
