#!/usr/bin/env bash
set -e
kubectl create ns ledger
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: { name: db, namespace: ledger }
spec:
  replicas: 1
  selector: { matchLabels: { app: db } }
  template:
    metadata: { labels: { app: db } }
    spec:
      containers:
        - { name: db, image: nginx:1.27-alpine, ports: [{ containerPort: 80 }] }
---
apiVersion: v1
kind: Service
metadata: { name: db, namespace: ledger }
spec:
  selector: { app: db }
  ports: [{ port: 80, targetPort: 80 }]
---
apiVersion: v1
kind: Pod
metadata: { name: api, namespace: ledger, labels: { app: api } }
spec:
  containers:
    - { name: api, image: busybox:1.37, command: ["sleep", "infinity"] }
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny-all, namespace: ledger }
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-api-to-db, namespace: ledger }
spec:
  podSelector: { matchLabels: { app: api } }
  policyTypes: [Egress]
  egress:
    - to: [{ podSelector: { matchLabels: { app: db } } }]
      ports: [{ protocol: TCP, port: 80 }]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: db-from-api, namespace: ledger }
spec:
  podSelector: { matchLabels: { app: db } }
  policyTypes: [Ingress]
  ingress:
    - from: [{ podSelector: { matchLabels: { app: api } } }]
      ports: [{ protocol: TCP, port: 80 }]
YAML
kubectl -n ledger rollout status deploy db --timeout=120s
kubectl -n ledger wait --for=condition=Ready pod/api --timeout=120s
