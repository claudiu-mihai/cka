#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/18-configmap-secret"
kubectl create ns config
kubectl -n config create secret generic legacy-token --from-literal=token="tk-$(date +%s | shasum | cut -c1-16)"
