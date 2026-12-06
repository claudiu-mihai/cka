#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq "cka-worker e unschedulable (cordoned)" "$(jp node cka-worker '{.spec.unschedulable}')" "true"
left=$(kubectl get pods -A --field-selector spec.nodeName=cka-worker \
  -o jsonpath='{range .items[?(@.metadata.ownerReferences[0].kind!="DaemonSet")]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}' | grep -c .)
eq "Pe cka-worker au rămas doar poduri de DaemonSet" "$left" "0"
eq "shop: 4 replici ready" "$(jp -n maint deploy shop '{.status.readyReplicas}')" "4"
crit "PDB shop-pdb există, minAvailable 3" bash -c '[ "$(kubectl -n maint get pdb shop-pdb -o jsonpath="{.spec.minAvailable}")" = 3 ]'
summary
