#!/usr/bin/env bash
podman exec cka-control-plane bash -c '
  if ! cmp -s /opt/cka-baseline/kubernetes/manifests/etcd.yaml /etc/kubernetes/manifests/etcd.yaml; then
    cp /opt/cka-baseline/kubernetes/manifests/etcd.yaml /etc/kubernetes/manifests/etcd.yaml
    sleep 5
    # forțează apiserver-ul să se reconecteze la datele originale
    mv /etc/kubernetes/manifests/kube-apiserver.yaml /root/ && sleep 10 && mv /root/kube-apiserver.yaml /etc/kubernetes/manifests/
  fi
  rm -rf /var/lib/etcd-restore /opt/cka
'
for i in $(seq 1 40); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete ns legacy-app --ignore-not-found
exit 0
