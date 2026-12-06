#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq "CRD backups.ops.cka.io e Established" "$(jp crd backups.ops.cka.io '{.status.conditions[?(@.type=="Established")].status}')" "True"
eq "Backup ops/nightly: schedule"      "$(jp -n ops backup nightly '{.spec.schedule}')" "0 2 * * *"
eq "Backup ops/nightly: retentionDays" "$(jp -n ops backup nightly '{.spec.retentionDays}')" "7"
eq "Backup ops/nightly: target"        "$(jp -n ops backup nightly '{.spec.target}')" "data-pvc"
want=$(kubectl get crd -o jsonpath='{range .items[?(@.spec.group=="gateway.networking.k8s.io")]}{.metadata.name}{"\n"}{end}' | sort)
got=$(grep -v '^\s*$' "$LAB_DIR/work/10-crd/gateway-crds.txt" 2>/dev/null | sed 's/^crd\///; s/^customresourcedefinition.apiextensions.k8s.io\///; s/[[:space:]]*$//' | sort)
eq "gateway-crds.txt conține exact CRD-urile Gateway API" "$got" "$want"
summary
