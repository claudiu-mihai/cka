#!/usr/bin/env bash
kubectl delete ns edge --ignore-not-found
rm -rf "$LAB_DIR/work/30-new-services-unreachable"
if kubectl -n kube-system get cm kube-proxy -o jsonpath='{.data.config\.conf}' | grep -q 'kubeconfig.yaml'; then
  kubectl -n kube-system get cm kube-proxy -o yaml \
    | sed 's#kubeconfig: /var/lib/kube-proxy/kubeconfig.yaml#kubeconfig: /var/lib/kube-proxy/kubeconfig.conf#' \
    | kubectl apply -f - >/dev/null
  kubectl -n kube-system delete pod -l k8s-app=kube-proxy --wait=true >/dev/null
fi
kubectl -n kube-system rollout status ds kube-proxy --timeout=90s >/dev/null
exit 0
