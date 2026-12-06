#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
M=/etc/kubernetes/manifests/kube-apiserver.yaml
crit "API server răspunde (/readyz)" kubectl get --raw /readyz
crit "--etcd-servers indică portul client 2379" onnode cka-control-plane "grep -q -- '--etcd-servers=https://127.0.0.1:2379' $M"
crit "--service-account-key-file indică un fișier existent" onnode cka-control-plane \
  "test -f \$(grep -o -- '--service-account-key-file=[^ ]*' $M | cut -d= -f2)"
crit "Niciun manifest în plus în /etc/kubernetes/manifests (backup-uri mutate în altă parte)" \
  onnode cka-control-plane "[ \$(ls /etc/kubernetes/manifests | wc -l) -eq 4 ]"
crit "Toate podurile din kube-system rulează" bash -c 'o=$(kubectl -n kube-system get pods --no-headers) && ! echo "$o" | grep -v Running'
summary
