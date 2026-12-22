#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq   "Nodul cka-worker2 e Ready" "$(jp node cka-worker2 '{.status.conditions[?(@.type=="Ready")].status}')" "True"
eq   "kubelet rulează (active)"  "$(onnode cka-worker2 'systemctl is-active kubelet')" "active"
eq   "kubelet pornește la boot (enabled)" "$(onnode cka-worker2 'systemctl is-enabled kubelet')" "enabled"
crit "clientCAFile indică un fișier existent" onnode cka-worker2 'test -f "$(awk "/clientCAFile:/{print \$2}" /var/lib/kubelet/config.yaml)"'
summary
