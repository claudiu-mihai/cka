#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/20-priority-affinity"
kubectl create ns sched
