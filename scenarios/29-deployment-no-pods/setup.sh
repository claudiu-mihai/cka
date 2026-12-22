#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/$SCENARIO"
podman exec cka-control-plane sed -i \
  's#--controllers=\*,bootstrapsigner,tokencleaner$#--controllers=*,bootstrapsigner,tokencleaner,-replicaset-controller#' \
  /etc/kubernetes/manifests/kube-controller-manager.yaml
# așteaptă repornirea controller-manager-ului cu noul flag
sleep 10
for i in $(seq 1 40); do
  # instanța nouă a preluat lease-ul și a pornit controllerele (fără replicaset)
  kubectl -n kube-system logs kube-controller-manager-cka-control-plane 2>/dev/null \
    | grep -q 'controller is disabled.*replicaset-controller' && break
  sleep 3
done
kubectl create ns cm-lab
kubectl -n cm-lab create deployment api --image=nginx:1.27-alpine --replicas=3
sleep 5
