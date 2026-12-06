#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
PV="pv data-pv"
eq "data-pv: 1Gi / RWO / Retain / manual" \
   "$(jp $PV '{.spec.capacity.storage}/{.spec.accessModes[0]}/{.spec.persistentVolumeReclaimPolicy}/{.spec.storageClassName}')" "1Gi/ReadWriteOnce/Retain/manual"
eq "data-pv: hostPath /mnt/data" "$(jp $PV '{.spec.hostPath.path}')" "/mnt/data"
eq "data-pvc Bound la data-pv" "$(jp -n storage pvc data-pvc '{.status.phase}/{.spec.volumeName}')" "Bound/data-pv"
eq "data-pvc cere 500Mi" "$(jp -n storage pvc data-pvc '{.spec.resources.requests.storage}')" "500Mi"
eq "pod writer rulează" "$(jp -n storage pod writer '{.status.phase}')" "Running"
eq "writer montează data-pvc" "$(jp -n storage pod writer '{.spec.volumes[*].persistentVolumeClaim.claimName}')" "data-pvc"
eq "/data/check.txt scris pe volum" "$(kubectl -n storage exec writer -- cat /data/check.txt 2>/dev/null)" "cka-ok"
eq "old-claim Bound la pv-legacy" "$(jp -n storage pvc old-claim '{.status.phase}/{.spec.volumeName}')" "Bound/pv-legacy"
crit "pv-legacy încă există" exists pv pv-legacy
summary
