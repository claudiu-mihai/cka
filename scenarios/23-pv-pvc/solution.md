# Soluție: PV / PVC

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: { name: data-pv }
spec:
  capacity: { storage: 1Gi }
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: { path: /mnt/data }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data-pvc, namespace: storage }
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: { requests: { storage: 500Mi } }
---
apiVersion: v1
kind: Pod
metadata: { name: writer, namespace: storage }
spec:
  containers:
    - name: writer
      image: busybox:1.37
      command: [sh, -c, 'echo cka-ok > /data/check.txt && sleep 3600']
      volumeMounts: [{ name: data, mountPath: /data }]
  volumes:
    - name: data
      persistentVolumeClaim: { claimName: data-pvc }
```
```bash
k apply -f storage.yaml
k -n storage get pvc                     # data-pvc Bound data-pv

# old-claim: cere ReadWriteMany, PV-ul oferă doar ReadWriteOnce
k -n storage get pvc old-claim -o yaml > old.yaml
vim old.yaml                             # accessModes: [ReadWriteOnce]; șterge status, uid, resourceVersion...
k -n storage delete pvc old-claim
k apply -f old.yaml
k -n storage get pvc old-claim           # Bound pv-legacy
```

**De reținut:**
- Potrivire PV↔PVC: storageClassName (inclusiv `""` explicit), accessModes, capacitate, `selector`, `volumeName`.
- Cu `storageClassName` omis în PVC și o SC default în cluster → PVC primește SC default (aici `standard`)
  și nu se mai leagă de PV-ul static. De aceea îl scrii **explicit**.
- Reclaim: `Retain` (PV rămâne `Released`, date păstrate, trebuie curățat manual `claimRef`), `Delete` (șters cu PVC-ul).
- Access modes: RWO (un nod), ROX, RWX (mai multe noduri), RWOP (un singur pod).
