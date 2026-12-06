#!/usr/bin/env bash
kubectl delete ns gw --ignore-not-found
kubectl delete gatewayclass cka-gateway-class --ignore-not-found
exit 0
