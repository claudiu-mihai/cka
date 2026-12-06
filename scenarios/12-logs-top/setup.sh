#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/12-logs-top"
kubectl create ns monitoring
for n in alpha beta gamma; do
  kubectl -n monitoring create deploy "idle-$n" --image=busybox:1.37 -- sh -c 'sleep 1d'
done
kubectl -n monitoring create deploy collector --image=busybox:1.37 -- sh -c 'while true; do :; done'
kubectl -n monitoring set resources deploy collector --limits=cpu=300m --requests=cpu=10m
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: logger, namespace: monitoring }
spec:
  containers:
    - name: app
      image: busybox:1.37
      command: [sh, -c]
      args:
        - |
          echo "2026-12-01T10:00:01 INFO starting service"
          echo "2026-12-01T10:00:02 ERROR cannot connect to db:5432"
          echo "2026-12-01T10:00:03 INFO retrying"
          echo "2026-12-01T10:00:04 WARN slow response 1200ms"
          echo "2026-12-01T10:00:05 ERROR timeout after 3 retries"
          echo "2026-12-01T10:00:06 INFO cache warmed"
          echo "2026-12-01T10:00:07 ERROR payment-api returned 503"
          sleep 1d
    - name: sidecar
      image: busybox:1.37
      command: [sh, -c, 'echo "sidecar ERROR this line must not be included"; sleep 1d']
EOF
kubectl -n monitoring wait --for=condition=Ready pod/logger --timeout=120s
kubectl -n monitoring rollout status deploy collector --timeout=120s
