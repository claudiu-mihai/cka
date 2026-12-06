#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq  "api are 3 replici ready" "$(jp -n shop deploy api '{.status.readyReplicas}')" "3"
eq  "nodeSelector neschimbat (disktype=ssd)" "$(jp -n shop deploy api '{.spec.template.spec.nodeSelector.disktype}')" "ssd"
eq  "cka-worker are label disktype=ssd" "$(jp node cka-worker '{.metadata.labels.disktype}')" "ssd"
eq  "taint-ul maintenance e încă pe cka-worker" "$(jp node cka-worker '{.spec.taints[?(@.key=="maintenance")].effect}')" "NoSchedule"
nodes=$(kubectl -n shop get pods -l app=api -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort -u | tr '\n' ' ')
eq  "toate podurile rulează pe cka-worker" "$nodes" "cka-worker "
summary
