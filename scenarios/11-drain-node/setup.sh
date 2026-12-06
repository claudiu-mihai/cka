#!/usr/bin/env bash
set -e
kubectl create ns maint
kubectl cordon cka-worker2
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: { name: shop, namespace: maint }
spec:
  replicas: 4
  selector: { matchLabels: { app: shop } }
  template:
    metadata: { labels: { app: shop } }
    spec:
      containers:
        - name: shop
          image: nginx:1.27-alpine
          volumeMounts: [{ name: cache, mountPath: /cache }]
      volumes: [{ name: cache, emptyDir: {} }]
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata: { name: shop-pdb, namespace: maint }
spec:
  minAvailable: 3
  selector: { matchLabels: { app: shop } }
---
apiVersion: v1
kind: Pod
metadata: { name: debug-tool, namespace: maint }
spec:
  nodeName: cka-worker
  containers:
    - name: tool
      image: busybox:1.37
      command: [sh, -c, sleep 1d]
EOF
kubectl -n maint rollout status deploy shop --timeout=120s
kubectl uncordon cka-worker2
