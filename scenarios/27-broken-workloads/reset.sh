#!/usr/bin/env bash
kubectl delete ns storefront --ignore-not-found
rm -rf "$LAB_DIR/work/27-broken-workloads"
exit 0
