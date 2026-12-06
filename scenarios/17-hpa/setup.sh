#!/usr/bin/env bash
set -e
kubectl create ns autoscale
kubectl -n autoscale create deploy web --image=nginx:1.27-alpine
kubectl -n autoscale set resources deploy web --requests=cpu=100m,memory=32Mi
kubectl -n autoscale rollout status deploy web --timeout=120s
