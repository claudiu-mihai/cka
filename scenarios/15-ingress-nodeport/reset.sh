#!/usr/bin/env bash
kubectl delete ns expose --ignore-not-found
kubectl delete ingressclass nginx --ignore-not-found
exit 0
