#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq "PriorityClass critical-batch = 1000000" "$(jp priorityclass critical-batch '{.value}')" "1000000"
gd=$(jp priorityclass critical-batch '{.globalDefault}'); exists priorityclass critical-batch && gd=${gd:-false}
eq "critical-batch nu e globalDefault" "$gd" "false"
eq "Workerii au label zone=eu-west-1" "$(jp node cka-worker '{.metadata.labels.zone}') $(jp node cka-worker2 '{.metadata.labels.zone}')" "eu-west-1 eu-west-1"
DP="-n sched deploy batch"
eq "batch: priorityClassName critical-batch" "$(jp $DP '{.spec.template.spec.priorityClassName}')" "critical-batch"
na=$(kubectl get $DP -o json 2>/dev/null | jq -r '.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[].matchExpressions[] | select(.key=="zone") | "\(.operator):\(.values|join(","))"')
eq "batch: nodeAffinity required zone In eu-west-1" "$na" "In:eu-west-1"
eq "batch: podAntiAffinity required pe kubernetes.io/hostname" \
   "$(jp $DP '{.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[0].topologyKey}')" "kubernetes.io/hostname"
eq "batch: 2 replici ready" "$(jp $DP '{.status.readyReplicas}')" "2"
nodes=$(kubectl -n sched get pods -l app=batch -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort -u | grep -c .)
eq "replicile sunt pe noduri diferite" "$nodes" "2"
eq "snc.txt = valoarea system-node-critical" "$(tr -d ' \n' <"$LAB_DIR/work/20-priority-affinity/snc.txt" 2>/dev/null)" "$(jp priorityclass system-node-critical '{.value}')"
summary
