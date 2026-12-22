#!/usr/bin/env bash
kubectl delete ns dns-test --ignore-not-found
rm -rf "$LAB_DIR/work/03-cluster-dns-broken"
if [ -f "$LAB_DIR/.state/coredns.image" ]; then
  kubectl -n kube-system get cm coredns -o yaml | sed 's/kubernetes cluster.locl/kubernetes cluster.local/' | kubectl replace -f -
  kubectl -n kube-system set image deploy/coredns coredns="$(cat "$LAB_DIR/.state/coredns.image")"
  kubectl -n kube-system scale deploy coredns --replicas 2
  kubectl -n kube-system rollout status deploy coredns --timeout=90s
fi
