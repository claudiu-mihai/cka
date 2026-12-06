#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
st=$(helm status webapp -n web -o json 2>/dev/null)
eq  "release webapp în ns web e deployed" "$(echo "$st" | jq -r '.info.status' 2>/dev/null)" "deployed"
rev=$(echo "$st" | jq -r '.version' 2>/dev/null)
crit "webapp a fost upgradat (revision ≥ 2)" test "${rev:-0}" -ge 2
eq  "webapp: 3 replici ready" "$(jp -n web deploy webapp '{.status.readyReplicas}')" "3"
eq  "webapp: imagine nginx:1.27-alpine" "$(jp -n web deploy webapp '{.spec.template.spec.containers[0].image}')" "nginx:1.27-alpine"
eq  "webapp: service NodePort 30080" "$(jp -n web svc webapp '{.spec.type}:{.spec.ports[0].nodePort}')" "NodePort:30080"
eq  "old-api: imaginea funcțională (1.26-alpine)" "$(jp -n legacy deploy old-api '{.spec.template.spec.containers[0].image}')" "nginx:1.26-alpine"
eq  "old-api: pod ready" "$(jp -n legacy deploy old-api '{.status.readyReplicas}')" "1"
desc=$(helm history old-api -n legacy -o json 2>/dev/null | jq -r '.[-1].description')
has "old-api: ultima revizie e un rollback (nu reinstall)" "$desc" "Rollback"
summary
