#!/usr/bin/env bash
set -e
W="$LAB_DIR/work/09-kustomize"
rm -rf "$W"; mkdir -p "$W/overlays"
cp -r "$LAB_DIR/scenarios/09-kustomize/base" "$W/"
(cd "$W/base" && shasum kustomization.yaml deployment.yaml service.yaml) >"$LAB_DIR/.state/09-base.sha"
