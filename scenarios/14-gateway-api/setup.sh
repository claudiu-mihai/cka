#!/usr/bin/env bash
set -e
kubectl create ns gw
for v in shop-web shop-api; do
  kubectl -n gw create deploy "$v" --image=nginx:1.27-alpine
done
kubectl -n gw expose deploy shop-web --port 80
kubectl -n gw expose deploy shop-api --port 8080 --target-port 80
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: { name: cka-gateway-class }
spec:
  controllerName: cka.io/gateway-controller
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: { name: web-ingress, namespace: gw }
spec:
  rules:
    - host: shop.cka.local
      http:
        paths:
          - path: /api
            pathType: Prefix
            backend: { service: { name: shop-api, port: { number: 8080 } } }
          - path: /
            pathType: Prefix
            backend: { service: { name: shop-web, port: { number: 80 } } }
EOF
