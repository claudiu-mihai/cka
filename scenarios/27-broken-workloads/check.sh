#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
for d in catalog cart checkout payments; do
  want=$(jp -n storefront deploy "$d" '{.spec.replicas}')
  got=$(jp -n storefront deploy "$d" '{.status.readyReplicas}')
  eq "$d: toate replicile Ready" "${got:-0}" "${want:-x}"
done
eq  "catalog folosește imaginea nginx:1.27-alpine" "$(jp -n storefront deploy catalog '{.spec.template.spec.containers[0].image}')" "nginx:1.27-alpine"
eq  "ConfigMap cart-config nemodificat" "$(jp -n storefront cm cart-config '{.data}')" '{"redis_host":"redis.storefront.svc"}'
eq  "cart citește REDIS_HOST din ConfigMap cart-config" \
    "$(jp -n storefront deploy cart '{.spec.template.spec.containers[0].env[?(@.name=="REDIS_HOST")].valueFrom.configMapKeyRef.name}')" "cart-config"
crit "checkout are încă livenessProbe" bash -c "[ -n \"\$(kubectl -n storefront get deploy checkout -o jsonpath='{.spec.template.spec.containers[0].livenessProbe}')\" ]"
rc=$(kubectl -n storefront get pods -l app=checkout --field-selector=status.phase=Running \
     -o jsonpath='{range .items[*]}{.status.containerStatuses[0].restartCount}{"\n"}{end}' 2>/dev/null | sort -n | tail -1)
eq  "podurile checkout nu mai restartează" "${rc:-x}" "0"
f="$LAB_DIR/work/27-broken-workloads/causes.txt"
crit "causes.txt are câte o linie pentru fiecare deployment" \
  bash -c "for d in catalog cart checkout payments; do grep -q \"^\$d:\" '$f' || exit 1; done"
summary
