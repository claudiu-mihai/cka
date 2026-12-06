#!/usr/bin/env bash
kubectl delete ns kprod --ignore-not-found
rm -rf "$LAB_DIR/work/09-kustomize"
exit 0
