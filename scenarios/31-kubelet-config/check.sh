#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq   "Nodul cka-worker e Ready" "$(jp node cka-worker '{.status.conditions[?(@.type=="Ready")].status}')" "True"
eq   "kubelet rulează (active)" "$(onnode cka-worker 'systemctl is-active kubelet')" "active"
eq   "kubelet pornește la boot (enabled)" "$(onnode cka-worker 'systemctl is-enabled kubelet')" "enabled"
crit "ExecStart indică binarul kubelet existent" onnode cka-worker \
     'b=$(systemctl show kubelet -p ExecStart | grep -o "path=[^ ;]*" | cut -d= -f2); test -x "$b"'
crit "kubelet.conf indică API server-ul pe 6443" onnode cka-worker \
     'grep -q "server: https://cka-control-plane:6443" /etc/kubernetes/kubelet.conf'
summary
