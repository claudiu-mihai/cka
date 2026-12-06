#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq "ConfigMap app-settings: MODE/PORT" "$(jp -n config cm app-settings '{.data.MODE}/{.data.PORT}')" "production/8080"
eq "Secret db-creds: username" "$(jp -n config secret db-creds '{.data.username}' | base64 -d 2>/dev/null)" "admin"
eq "Secret db-creds: password" "$(jp -n config secret db-creds '{.data.password}' | base64 -d 2>/dev/null)" 'S3cr3t!pass'
eq "Pod app rulează" "$(jp -n config pod app '{.status.phase}')" "Running"
envs=$(kubectl -n config exec app -- env 2>/dev/null)
has "env MODE=production (envFrom)" "$envs" "MODE=production"
has "env PORT=8080 (envFrom)"       "$envs" "PORT=8080"
has "env DB_USER=admin (secretKeyRef)" "$envs" "DB_USER=admin"
eq "Secret montat la /etc/db (password)" "$(kubectl -n config exec app -- cat /etc/db/password 2>/dev/null)" 'S3cr3t!pass'
ro=$(kubectl -n config get pod app -o json 2>/dev/null | jq -r '.spec.containers[0].volumeMounts[] | select(.mountPath=="/etc/db") | .readOnly')
eq "Mount /etc/db e readOnly" "$ro" "true"
eq "token.txt conține token-ul decodat" "$(tr -d '\n' <"$LAB_DIR/work/18-configmap-secret/token.txt" 2>/dev/null)" \
   "$(jp -n config secret legacy-token '{.data.token}' | base64 -d)"
summary
