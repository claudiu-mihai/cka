#!/usr/bin/env bash
kubectl delete ns maint --ignore-not-found
kubectl uncordon cka-worker cka-worker2 2>/dev/null
exit 0
