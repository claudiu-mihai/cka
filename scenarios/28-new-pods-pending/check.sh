#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
M=/etc/kubernetes/manifests/kube-scheduler.yaml
eq   "kube-scheduler Ready" \
     "$(jp -n kube-system pod kube-scheduler-cka-control-plane '{.status.conditions[?(@.type=="Ready")].status}')" "True"
crit "comanda containerului este kube-scheduler" onnode cka-control-plane "grep -qE -- '- kube-scheduler\$' $M"
crit "--kubeconfig indică un fișier existent" onnode cka-control-plane \
     "test -f \$(grep -o -- '--kubeconfig=[^ ]*' $M | cut -d= -f2)"
crit "Niciun manifest în plus în /etc/kubernetes/manifests" \
     onnode cka-control-plane "[ \$(ls /etc/kubernetes/manifests | wc -l) -eq 4 ]"
eq   "web: 3 replici Ready" "$(jp -n pending-app deploy web '{.status.readyReplicas}')" "3"
crit "podurile web nu au nodeName fixat în template" \
     bash -c "[ -z \"\$(kubectl -n pending-app get deploy web -o jsonpath='{.spec.template.spec.nodeName}')\" ]"
summary
