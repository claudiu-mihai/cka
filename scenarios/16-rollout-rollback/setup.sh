#!/usr/bin/env bash
set -e
kubectl create ns release
kubectl -n release create deploy checkout --image=nginx:1.26-alpine --replicas=2
kubectl -n release rollout status deploy checkout --timeout=120s
kubectl -n release set image deploy/checkout nginx=nginx:1.26-alpinee
