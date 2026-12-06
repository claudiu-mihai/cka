#!/usr/bin/env bash
set -e
kubectl create ns shop
kubectl taint node cka-worker maintenance=planned:NoSchedule --overwrite
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: { name: api, namespace: shop }
spec:
  replicas: 3
  selector: { matchLabels: { app: api } }
  template:
    metadata: { labels: { app: api } }
    spec:
      nodeSelector: { disktype: ssd }
      containers:
        - name: api
          image: nginx:1.27-alpine
          resources:
            requests: { cpu: 50m, memory: 32Gi }
EOF
