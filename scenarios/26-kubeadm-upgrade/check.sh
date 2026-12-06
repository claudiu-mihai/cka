#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
source "$LAB_DIR/vm/lib.sh"
# ținta = ultimul patch 1.35 disponibil în repo-ul APT (pachetele pot întârzia față de release)
target=$(vmsh cka-cp "apt-cache madison kubeadm | awk '{print \$3}' | sort -V | tail -1" 2>/dev/null | sed 's/-.*//; s/^/v/')
case "$target" in v1.35.*) ;; *) target=$(curl -fsSL https://dl.k8s.io/release/stable-1.35.txt 2>/dev/null || echo v1.35);; esac
has "kubeadm pe cka-cp = $target"        "$(vmsh cka-cp 'kubeadm version -o short')" "$target"
has "API server rulează $target"          "$(vmk version -o json 2>/dev/null | jq -r .serverVersion.gitVersion)" "$target"
eq  "kubelet cka-cp = $target"            "$(vmk get node cka-cp -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)" "$target"
has "kubectl pe cka-cp = $target"         "$(vmsh cka-cp 'kubectl version --client -o json' | jq -r .clientVersion.gitVersion)" "$target"
has "kubeadm pe cka-w1 = $target"         "$(vmsh cka-w1 'kubeadm version -o short')" "$target"
eq  "kubelet cka-w1 = $target"            "$(vmk get node cka-w1 -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)" "$target"
eq  "Ambele noduri Ready"                 "$(vmk get nodes --no-headers 2>/dev/null | awk '{print $2}' | sort -u | tr -d '\n')" "Ready"
eq  "Niciun nod cordoned"                 "$(vmk get nodes -o jsonpath='{.items[*].spec.unschedulable}' 2>/dev/null)" ""
crit "Pachetele sunt din nou hold"        vmsh cka-w1 'apt-mark showhold | grep -q kubelet'
summary
