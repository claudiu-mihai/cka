#!/usr/bin/env bash
kubectl delete ns config --ignore-not-found
rm -rf "$LAB_DIR/work/18-configmap-secret"
exit 0
