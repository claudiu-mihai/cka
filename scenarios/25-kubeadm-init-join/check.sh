#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
source "$LAB_DIR/vm/lib.sh"
crit "Control plane inițializat (/etc/kubernetes/admin.conf)" vmsh cka-cp 'test -f /etc/kubernetes/admin.conf'
crit "kubectl configurat pentru root" vmsh cka-cp 'kubectl get --raw /readyz'
eq   "Pod CIDR 192.168.0.0/16" "$(vmk get cm -n kube-system kubeadm-config -o jsonpath='{.data.ClusterConfiguration}' 2>/dev/null | awk '/podSubnet/{print $2}')" "192.168.0.0/16"
has  "API server anunță adresa 192.168.104.x" "$(vmk get ep kubernetes -o jsonpath='{.subsets[0].addresses[0].ip}' 2>/dev/null)" "192.168.104."
crit "Calico rulează" bash -c "[ \"\$(limactl shell cka-cp sudo kubectl --kubeconfig /etc/kubernetes/admin.conf -n kube-system get ds calico-node -o jsonpath='{.status.numberReady}' 2>/dev/null)\" = 2 ]"
eq   "cka-cp Ready" "$(vmk get node cka-cp -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" "True"
eq   "cka-w1 Ready (joined)" "$(vmk get node cka-w1 -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" "True"
summary
