#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
AS="--as=system:serviceaccount:finance:report-bot"
can() { kubectl auth can-i "$@" $AS 2>/dev/null; }
crit "ServiceAccount report-bot există" exists -n finance sa report-bot
eq   "poate list pods în finance"        "$(can list pods -n finance)" "yes"
eq   "poate watch pods în finance"       "$(can watch pods -n finance)" "yes"
eq   "poate get pods/log în finance"     "$(can get pods --subresource=log -n finance)" "yes"
eq   "NU poate delete pods în finance"   "$(can delete pods -n finance)" "no"
eq   "NU poate list secrets în finance"  "$(can list secrets -n finance)" "no"
eq   "NU poate list pods în default"     "$(can list pods -n default)" "no"
eq   "poate list nodes"                  "$(can list nodes)" "yes"
eq   "NU poate delete nodes"             "$(can delete nodes)" "no"
eq   "RoleBinding report-bot-pod-reader → Role pod-reader" "$(jp -n finance rolebinding report-bot-pod-reader '{.roleRef.kind}/{.roleRef.name}')" "Role/pod-reader"
eq   "ClusterRoleBinding report-bot-node-viewer → node-viewer" "$(jp clusterrolebinding report-bot-node-viewer '{.roleRef.name}')" "node-viewer"
eq   "deploy reporter rulează cu SA report-bot" "$(jp -n finance deploy reporter '{.spec.template.spec.serviceAccountName}')" "report-bot"
summary
