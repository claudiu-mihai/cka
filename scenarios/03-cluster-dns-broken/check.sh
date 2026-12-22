#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq  "coredns are 2 replici ready" "$(jp -n kube-system deploy coredns '{.status.readyReplicas}')" "2"
has "Corefile servește zona cluster.local" "$(jp -n kube-system cm coredns '{.data.Corefile}')" "kubernetes cluster.local "
out=$(netprobe dns-test 'nslookup web.dns-test.svc.cluster.local')
has "web.dns-test.svc.cluster.local se rezolvă" "$out" "Name:"
eq  "dns-ip.txt conține ClusterIP-ul kube-dns" \
    "$(tr -d ' \n' <"$LAB_DIR/work/03-cluster-dns-broken/dns-ip.txt" 2>/dev/null)" "$(jp -n kube-system svc kube-dns '{.spec.clusterIP}')"
summary
