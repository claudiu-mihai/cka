#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
DP="-n release deploy checkout"
eq "strategy RollingUpdate maxUnavailable=0" "$(jp $DP '{.spec.strategy.rollingUpdate.maxUnavailable}')" "0"
eq "strategy RollingUpdate maxSurge=1"       "$(jp $DP '{.spec.strategy.rollingUpdate.maxSurge}')" "1"
eq "imagine nginx:1.27-alpine"               "$(jp $DP '{.spec.template.spec.containers[0].image}')" "nginx:1.27-alpine"
eq "4 replici, toate updatate și ready"      "$(jp $DP '{.status.replicas}/{.status.updatedReplicas}/{.status.readyReplicas}')" "4/4/4"
imgs=$(kubectl -n release get rs -o jsonpath='{range .items[*]}{.spec.template.spec.containers[0].image}{"\n"}{end}' | grep -c .)
crit "istoric: au existat ≥3 revizii (rollback + update)" test "$imgs" -ge 3
summary
