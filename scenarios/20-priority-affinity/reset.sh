#!/usr/bin/env bash
kubectl delete ns sched --ignore-not-found
kubectl delete priorityclass critical-batch --ignore-not-found
kubectl label node cka-worker cka-worker2 zone- 2>/dev/null
rm -rf "$LAB_DIR/work/20-priority-affinity"
exit 0
