#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
DP="-n sidecar deploy web-logs"
eq "log-shipper e init container cu restartPolicy: Always" \
   "$(jp $DP '{.spec.template.spec.initContainers[?(@.name=="log-shipper")].restartPolicy}')" "Always"
eq "log-shipper: imagine busybox:1.37" "$(jp $DP '{.spec.template.spec.initContainers[?(@.name=="log-shipper")].image}')" "busybox:1.37"
eq "log-shipper montează logs la /var/log/app" \
   "$(jp $DP '{.spec.template.spec.initContainers[?(@.name=="log-shipper")].volumeMounts[?(@.name=="logs")].mountPath}')" "/var/log/app"
eq "containerul app neschimbat (un singur container în spec.containers)" "$(jp $DP '{.spec.template.spec.containers[*].name}')" "app"
eq "deployment complet ready" "$(jp $DP '{.status.updatedReplicas}/{.status.readyReplicas}')" "1/1"
pod=$(kubectl -n sidecar get pods -l app=web-logs -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp==null) | select(any(.spec.initContainers[]?; .name=="log-shipper"))][0].metadata.name')
has "logs -c log-shipper arată liniile aplicației" "$(kubectl -n sidecar logs "$pod" -c log-shipper --tail=5 2>/dev/null)" "served"
summary
