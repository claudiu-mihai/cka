#!/usr/bin/env bash
kubectl delete ns apps --ignore-not-found
kubectl delete sc fast --ignore-not-found
kubectl annotate sc standard storageclass.kubernetes.io/is-default-class=true --overwrite >/dev/null 2>&1
rm -rf "$LAB_DIR/work/24-storageclass"
exit 0
