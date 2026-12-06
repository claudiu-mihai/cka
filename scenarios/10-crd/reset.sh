#!/usr/bin/env bash
kubectl delete ns ops --ignore-not-found
kubectl delete crd backups.ops.cka.io --ignore-not-found
rm -rf "$LAB_DIR/work/10-crd"
exit 0
