#!/usr/bin/env bash
set -e
kubectl create ns team-a
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata: { name: legacy-quota, namespace: team-a }
spec:
  hard:
    pods: "10"
    requests.cpu: "4"
    limits.memory: 4Gi
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: worker, namespace: team-a }
spec:
  replicas: 3
  selector: { matchLabels: { app: worker } }
  template:
    metadata: { labels: { app: worker } }
    spec:
      containers:
        - name: worker
          image: busybox:1.37
          command: [sh, -c, sleep 1d]
EOF
