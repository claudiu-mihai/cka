#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
LR="-n team-a limitrange defaults"
eq "LimitRange defaultRequest cpu/memory" "$(jp $LR '{.spec.limits[?(@.type=="Container")].defaultRequest.cpu}/{.spec.limits[?(@.type=="Container")].defaultRequest.memory}')" "100m/64Mi"
eq "LimitRange default (limits) cpu/memory" "$(jp $LR '{.spec.limits[?(@.type=="Container")].default.cpu}/{.spec.limits[?(@.type=="Container")].default.memory}')" "200m/128Mi"
RQ="-n team-a resourcequota team-a-quota"
eq "Quota pods/requests.cpu/limits.memory" "$(jp $RQ '{.spec.hard.pods}/{.spec.hard.requests\.cpu}/{.spec.hard.limits\.memory}')" "5/1/1Gi"
eq "worker: 3 replici ready" "$(jp -n team-a deploy worker '{.status.readyReplicas}')" "3"
eq "worker: fără resources setate manual în deployment" "$(jp -n team-a deploy worker '{.spec.template.spec.containers[0].resources}')" "{}"
pod=$(kubectl -n team-a get pods -l app=worker -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
eq "podurile au primit defaults din LimitRange" "$(jp -n team-a pod "${pod:-x}" '{.spec.containers[0].resources.requests.cpu}')" "100m"
summary
