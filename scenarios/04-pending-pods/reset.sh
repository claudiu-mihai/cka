#!/usr/bin/env bash
kubectl delete ns shop --ignore-not-found
kubectl taint node cka-worker maintenance- 2>/dev/null
kubectl label node cka-worker disktype- 2>/dev/null
exit 0
