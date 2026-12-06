# Soluție: etcd backup & restore

```bash
cka ssh cka-control-plane
grep -E 'cert-file|key-file|trusted-ca-file|listen-client' /etc/kubernetes/manifests/etcd.yaml

# 1. Backup
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/cka/etcd-backup.db
etcdutl snapshot status /opt/cka/etcd-backup.db -w table

# 2. Restore (fără certificate — e o operație pe fișier)
etcdutl snapshot restore /opt/cka/legacy.db --data-dir /var/lib/etcd-restore
#  (etcd ≤3.5: etcdctl snapshot restore ... --data-dir ... — în 3.6 a fost scos din etcdctl)
#  ETCDCTL_API=3 nu mai e necesar din 3.4 (v3 e implicit); în 3.6 dă doar un warning.

vim /etc/kubernetes/manifests/etcd.yaml
#   volumes:
#   - hostPath:
#       path: /var/lib/etcd-restore     ← doar asta
#       type: DirectoryOrCreate
#     name: etcd-data
# kubelet repornește etcd automat. Urmărește:
watch crictl ps            # etcd + kube-apiserver revin în ~1 min
exit
k get ns legacy-app
```

**De ce schimbi hostPath și nu `--data-dir`:** în container, etcd scrie tot în `/var/lib/etcd` (mountPath).
Schimbând hostPath, montezi alt director de pe nod în același loc din container — minim de modificări, minim de riscuri.
(Alternativa: schimbi și `--data-dir`, și `mountPath`, și `hostPath` — trei locuri unde poți greși.)

**Capcane:**
- Fără `--endpoints` și certificate, `snapshot save` dă timeout — nu e o eroare de permisiuni, e TLS.
- Restore într-un director **care nu există** (etcdutl îl creează). Dacă există deja, eșuează.
- Dacă apiserver-ul nu revine: `crictl ps -a | grep etcd`, `crictl logs <id>`. Uneori ajută să muți temporar
  manifestul apiserver-ului afară și înapoi (îl repornește).
- La examen nu ai voie să ștergi clusterul; restore-ul afectează *tot* clusterul — e normal.
