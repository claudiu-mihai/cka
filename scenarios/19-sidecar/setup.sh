#!/usr/bin/env bash
set -e
kubectl create ns sidecar
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: { name: web-logs, namespace: sidecar }
spec:
  replicas: 1
  selector: { matchLabels: { app: web-logs } }
  template:
    metadata: { labels: { app: web-logs } }
    spec:
      containers:
        - name: app
          image: busybox:1.37
          command: [sh, -c, 'i=0; while true; do i=$((i+1)); echo "$(date -Iseconds) request $i served" >> /var/log/app/app.log; sleep 2; done']
          volumeMounts: [{ name: logs, mountPath: /var/log/app }]
      volumes:
        - name: logs
          emptyDir: {}
EOF
kubectl -n sidecar rollout status deploy web-logs --timeout=120s
