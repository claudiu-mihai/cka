#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
W="$LAB_DIR/work/09-kustomize"
crit "Base-ul nu a fost modificat" bash -c "cd '$W/base' && shasum -c '$LAB_DIR/.state/09-base.sha'"
crit "overlays/prod/kustomization.yaml există și se randează" kubectl kustomize "$W/overlays/prod"
crit "Namespace kprod există" exists ns kprod
eq   "Deployment prod-web: 3 replici ready" "$(jp -n kprod deploy prod-web '{.status.readyReplicas}')" "3"
eq   "Deployment prod-web: label env=prod" "$(jp -n kprod deploy prod-web '{.metadata.labels.env}')" "prod"
eq   "Selectorul include env=prod" "$(jp -n kprod deploy prod-web '{.spec.selector.matchLabels.env}')" "prod"
eq   "Service prod-web există cu label env=prod" "$(jp -n kprod svc prod-web '{.metadata.labels.env}')" "prod"
cm=$(jp -n kprod deploy prod-web '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')
has  "Deployment-ul folosește ConfigMap-ul generat prod-app-config-<hash>" "$cm" "prod-app-config-"
eq   "LOG_LEVEL=warn în ConfigMap-ul folosit" "$(jp -n kprod cm "${cm:-x}" '{.data.LOG_LEVEL}')" "warn"
summary
