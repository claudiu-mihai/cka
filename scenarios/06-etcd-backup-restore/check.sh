#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
crit "/opt/cka/etcd-backup.db e un snapshot valid" onnode cka-control-plane 'etcdutl snapshot status /opt/cka/etcd-backup.db'
crit "Backup-ul e nou (diferit de legacy.db)" onnode cka-control-plane 'test -s /opt/cka/etcd-backup.db && ! cmp -s /opt/cka/etcd-backup.db /opt/cka/legacy.db'
crit "/var/lib/etcd-restore conține date etcd" onnode cka-control-plane 'test -d /var/lib/etcd-restore/member/snap'
crit "etcd.yaml montează /var/lib/etcd-restore" onnode cka-control-plane 'grep -q "path: /var/lib/etcd-restore" /etc/kubernetes/manifests/etcd.yaml'
crit "API server răspunde" kubectl get --raw /readyz
crit "Namespace-ul legacy-app a revenit (cu ConfigMap app-config)" exists -n legacy-app configmap app-config
summary
