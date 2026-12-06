#!/usr/bin/env bash
set -e
kubectl create ns netpol-app
kubectl create ns observe;  kubectl label ns observe team=monitoring
kubectl create ns other
for a in frontend backend db; do
  kubectl -n netpol-app run "$a" --image=nginx:1.27-alpine --labels="app=$a" --port 80
done
kubectl -n netpol-app wait --for=condition=Ready pod --all --timeout=120s
