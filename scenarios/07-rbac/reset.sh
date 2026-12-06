#!/usr/bin/env bash
kubectl delete ns finance --ignore-not-found
kubectl delete clusterrole node-viewer --ignore-not-found
kubectl delete clusterrolebinding report-bot-node-viewer --ignore-not-found
exit 0
