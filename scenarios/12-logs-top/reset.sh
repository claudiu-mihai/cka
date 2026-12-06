#!/usr/bin/env bash
kubectl delete ns monitoring --ignore-not-found
rm -rf "$LAB_DIR/work/12-logs-top"
exit 0
