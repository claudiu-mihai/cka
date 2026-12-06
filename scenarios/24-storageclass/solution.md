# Soluție: StorageClass

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: cache, namespace: apps }
spec:
  accessModes: [ReadWriteOnce]
  resources: { requests: { storage: 200Mi } }
---
apiVersion: v1
kind: Pod
metadata: { name: cache-user, namespace: apps }
spec:
  containers:
    - name: c
      image: busybox:1.37
      command: [sleep, "3600"]
      volumeMounts: [{ name: cache, mountPath: /cache }]
  volumes:
    - name: cache
      persistentVolumeClaim: { claimName: cache }
```
```bash
k annotate sc standard storageclass.kubernetes.io/is-default-class=false --overwrite
k apply -f sc.yaml                  # ordinea contează: întâi SC default, apoi PVC-ul
k get sc                            # fast (default)
k -n apps get pvc,pod
k get sc standard -o jsonpath='{.provisioner}' > ~/devbox/cka/work/24-storageclass/provisioner.txt
```

**De reținut:**
- SC default se aplică la **crearea** PVC-ului (admission). Un PVC creat înainte rămâne cu clasa veche.
- Două SC-uri default → se alege cea mai nouă (dar e o configurație greșită — examenul cere „only”).
- `WaitForFirstConsumer` = PV-ul se creează după ce scheduler-ul alege nodul (topologie corectă pentru volume locale).
- `allowVolumeExpansion: true` → poți mări PVC-ul editând `spec.resources.requests.storage` (doar în sus).
