#!/usr/bin/env bash
helm uninstall webapp -n web 2>/dev/null
helm uninstall old-api -n legacy 2>/dev/null
kubectl delete ns web legacy --ignore-not-found
rm -rf "$LAB_DIR/work/08-helm"
exit 0
