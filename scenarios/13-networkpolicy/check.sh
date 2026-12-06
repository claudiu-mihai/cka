#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
crit "NetworkPolicy default-deny-ingress există" exists -n netpol-app netpol default-deny-ingress
crit "NetworkPolicy backend-allow există"        exists -n netpol-app netpol backend-allow
crit "NetworkPolicy db-allow există"             exists -n netpol-app netpol db-allow

BIP=$(jp -n netpol-app pod backend '{.status.podIP}'); DIP=$(jp -n netpol-app pod db '{.status.podIP}')
FIP=$(jp -n netpol-app pod frontend '{.status.podIP}')
reach() { netprobe "$1" "wget -qO- -T 3 http://$2 >/dev/null && echo OPEN || echo CLOSED" "$3" | tail -1; }

eq "frontend → backend:80 permis"            "$(reach netpol-app "$BIP" app=frontend)" "OPEN"
eq "observe (team=monitoring) → backend permis" "$(reach observe "$BIP" run=probe)" "OPEN"
eq "pod fără label din netpol-app → backend blocat" "$(reach netpol-app "$BIP" app=random)" "CLOSED"
eq "namespace other → backend blocat"        "$(reach other "$BIP" app=frontend)" "CLOSED"
eq "backend → db permis"                     "$(reach netpol-app "$DIP" app=backend)" "OPEN"
eq "frontend → db blocat"                    "$(reach netpol-app "$DIP" app=frontend)" "CLOSED"
eq "backend → frontend blocat (default deny)" "$(reach netpol-app "$FIP" app=backend)" "CLOSED"
summary
