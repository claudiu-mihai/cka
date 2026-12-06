# StorageClass and dynamic provisioning
> Domain: Storage · Weight: 5% · ~7 min

1. Create a StorageClass `fast` that uses the provisioner `rancher.io/local-path`, reclaim policy `Delete`,
   volume binding mode `WaitForFirstConsumer` and allows volume expansion.
2. Make `fast` the **only** default StorageClass in the cluster.
3. In namespace `apps` (exists), create a PVC `cache` of `200Mi` (`ReadWriteOnce`) **without** specifying a
   storageClassName, and a pod `cache-user` (image `busybox:1.37`, `sleep 3600`) that mounts it at `/cache`.
4. Write the name of the provisioner used by StorageClass `standard` to
   `~/devbox/cka/work/24-storageclass/provisioner.txt`.
