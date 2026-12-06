#!/usr/bin/env bash
set -e
kubectl create ns storage
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata: { name: pv-legacy }
spec:
  capacity: { storage: 2Gi }
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: legacy
  hostPath: { path: /mnt/legacy }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: old-claim, namespace: storage }
spec:
  accessModes: [ReadWriteMany]
  storageClassName: legacy
  resources: { requests: { storage: 1Gi } }
EOF
