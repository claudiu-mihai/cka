#!/usr/bin/env bash
set -e
mkdir -p "$LAB_DIR/work/08-helm"
rm -rf "$LAB_DIR/work/08-helm/webapp"
cp -r "$LAB_DIR/scenarios/08-helm/chart/webapp" "$LAB_DIR/work/08-helm/"
helm install old-api "$LAB_DIR/work/08-helm/webapp" -n legacy --create-namespace --wait --timeout 2m
helm upgrade old-api "$LAB_DIR/work/08-helm/webapp" -n legacy --set image.tag=1.26-alpne
