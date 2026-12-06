#!/usr/bin/env bash
kubectl delete ns storage --ignore-not-found
kubectl delete pv data-pv pv-legacy --ignore-not-found
exit 0
