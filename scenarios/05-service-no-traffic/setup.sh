#!/usr/bin/env bash
set -e
kubectl create ns blog
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: { name: frontend, namespace: blog, labels: { app: frontend } }
spec:
  replicas: 2
  selector: { matchLabels: { app: frontend, tier: web } }
  template:
    metadata: { labels: { app: frontend, tier: web } }
    spec:
      containers:
        - name: nginx
          image: nginx:1.27-alpine
          ports: [{ name: http, containerPort: 80 }]
---
apiVersion: v1
kind: Service
metadata: { name: frontend-svc, namespace: blog }
spec:
  selector: { app: front-end, tier: web }
  ports: [{ port: 80, targetPort: 8080 }]
EOF
kubectl -n blog rollout status deploy frontend --timeout=120s
