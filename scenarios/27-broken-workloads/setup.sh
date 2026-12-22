#!/usr/bin/env bash
set -e
kubectl create ns storefront
mkdir -p "$LAB_DIR/work/$SCENARIO"
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: { name: cart-config, namespace: storefront }
data:
  redis_host: redis.storefront.svc
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: catalog, namespace: storefront }
spec:
  replicas: 2
  selector: { matchLabels: { app: catalog } }
  template:
    metadata: { labels: { app: catalog } }
    spec:
      containers:
        - { name: web, image: "nginx:1.27-alpne" }
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: cart, namespace: storefront }
spec:
  replicas: 1
  selector: { matchLabels: { app: cart } }
  template:
    metadata: { labels: { app: cart } }
    spec:
      containers:
        - name: app
          image: busybox:1.37
          command: ["sh", "-c", "echo using $REDIS_HOST; sleep 3600"]
          env:
            - name: REDIS_HOST
              valueFrom: { configMapKeyRef: { name: cart-config, key: REDIS_HOST } }
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: checkout, namespace: storefront }
spec:
  replicas: 2
  selector: { matchLabels: { app: checkout } }
  template:
    metadata: { labels: { app: checkout } }
    spec:
      containers:
        - name: web
          image: nginx:1.27-alpine
          ports: [{ containerPort: 80 }]
          livenessProbe:
            httpGet: { path: /, port: 8080 }
            initialDelaySeconds: 3
            periodSeconds: 3
            failureThreshold: 2
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: payments, namespace: storefront }
spec:
  replicas: 1
  selector: { matchLabels: { app: payments } }
  template:
    metadata: { labels: { app: payments } }
    spec:
      containers:
        - name: worker
          image: busybox:1.37
          command: ["sh", "-c", "sleeep 3600"]
YAML
sleep 15
