#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq   "default-deny-all nemodificat" \
     "$(jp -n finance netpol default-deny-all '{.spec.podSelector}{.spec.policyTypes}{.spec.ingress}{.spec.egress}')" '{}["Ingress","Egress"]'
crit "NetworkPolicy allow-dns există" exists -n finance netpol allow-dns
ports=$(jp -n finance netpol allow-dns '{range .spec.egress[*].ports[*]}{.port}{"\n"}{end}' | sort -u | tr '\n' ' ')
eq   "allow-dns permite doar portul 53" "$ports" "53 "
has  "pod app=api: http://db răspunde după nume" "$(netprobe finance 'wget -qO- -T 5 http://db' 'app=api')" "Welcome to nginx"
out=$(netprobe finance 'wget -qO- -T 4 http://db.finance.svc.cluster.local && echo LEAK' 'app=other')
crit "pod fără app=api: db rămâne inaccesibil" bash -c "! echo '$out' | grep -q LEAK"
summary
