#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
SP="-n default pod static-web-cka-worker2"
eq "Mirror pod static-web-cka-worker2 rulează" "$(jp $SP '{.status.phase}')" "Running"
eq "Imagine nginx:1.27-alpine" "$(jp $SP '{.spec.containers[0].image}')" "nginx:1.27-alpine"
eq "Container port 80" "$(jp $SP '{.spec.containers[0].ports[0].containerPort}')" "80"
eq "Label tier=static" "$(jp $SP '{.metadata.labels.tier}')" "static"
eq "E static (owner = Node)" "$(jp $SP '{.metadata.ownerReferences[0].kind}')" "Node"
crit "Manifestul e în staticPodPath pe cka-worker2" onnode cka-worker2 'grep -lq static-web /etc/kubernetes/manifests/*'
eq "scheduler-node.txt" "$(tr -d ' \n' 2>/dev/null <"$LAB_DIR/work/21-static-pod/scheduler-node.txt")" "cka-control-plane"
eq "scheduler-manifest.txt" "$(tr -d ' \n' 2>/dev/null <"$LAB_DIR/work/21-static-pod/scheduler-manifest.txt")" "/etc/kubernetes/manifests/kube-scheduler.yaml"
summary
