#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
M=/etc/kubernetes/manifests/kube-controller-manager.yaml
crit "--controllers nu mai dezactivează niciun controller" onnode cka-control-plane \
     "grep -q -- '--controllers=' $M && ! grep -- '--controllers=' $M | grep -q ',-'"
eq   "kube-controller-manager Ready" \
     "$(jp -n kube-system pod kube-controller-manager-cka-control-plane '{.status.conditions[?(@.type=="Ready")].status}')" "True"
crit "Niciun manifest în plus în /etc/kubernetes/manifests" \
     onnode cka-control-plane "[ \$(ls /etc/kubernetes/manifests | wc -l) -eq 4 ]"
eq   "api: 3 replici Ready" "$(jp -n cm-lab deploy api '{.status.readyReplicas}')" "3"
eq   "Deployment-ul api e cel original (generation 1)" "$(jp -n cm-lab deploy api '{.metadata.generation}')" "1"
f="$LAB_DIR/work/29-controller-manager/cause.txt"
crit "cause.txt numește controller-manager și flagul --controllers" \
     bash -c "grep -qi 'controller-manager' '$f' && grep -q -- '--controllers' '$f'"
summary
