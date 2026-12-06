# PersistentVolume and PersistentVolumeClaim
> Domain: Storage · Weight: 5% · ~8 min

1. Create a PersistentVolume `data-pv`: capacity `1Gi`, access mode `ReadWriteOnce`, reclaim policy `Retain`,
   storageClassName `manual`, `hostPath` `/mnt/data` on the node.
2. In namespace `storage` (exists), create a PVC `data-pvc` requesting `500Mi` that binds to `data-pv`.
3. Create a pod `writer` (image `busybox:1.37`) in `storage` that mounts the PVC at `/data` and runs
   `sh -c 'echo cka-ok > /data/check.txt && sleep 3600'`.
4. The PVC `old-claim` in `storage` is stuck in `Pending`. Fix it **without** deleting `pv-legacy`.
