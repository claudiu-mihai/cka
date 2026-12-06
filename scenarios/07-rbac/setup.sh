#!/usr/bin/env bash
set -e
kubectl create ns finance
kubectl -n finance create deploy reporter --image=busybox:1.37 -- sh -c 'sleep 1d'
