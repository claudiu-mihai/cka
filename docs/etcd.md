# etcd — backup & restore (v1.35, etcd 3.6)

> **Schimbare în etcd 3.6:** `etcdctl snapshot status/restore` au fost eliminate.
> `etcdctl` → doar `snapshot save` (vorbește cu serverul prin rețea).
> `etcdutl` → `snapshot status` și `snapshot restore` (lucrează direct pe fișier, fără certificate).

## 0. Pregătire
```bash
ssh controlplane
sudo -i
```
etcd rulează ca static pod pe control plane, iar certificatele și data-dir-ul sunt pe acel nod.

## 1. Găsești path-urile (nu le ține minte, citește-le)
```bash
grep -E 'listen-client|cert-file|key-file|trusted-ca|data-dir' /etc/kubernetes/manifests/etcd.yaml
```
| Flag din etcd.yaml | Flag pentru etcdctl |
|---|---|
| `--listen-client-urls` (`https://127.0.0.1:2379`) | `--endpoints` |
| `--trusted-ca-file` | `--cacert` |
| `--cert-file` | `--cert` |
| `--key-file` | `--key` |

Mnemonic: **ca, cert, key** → `--cacert`, `--cert`, `--key`.

## 2. Backup
```bash
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/etcd-backup.db

etcdutl snapshot status /opt/etcd-backup.db -w table    # verificare: hash, revision, total keys
```
**De ce certificate:** etcd cere mTLS. Fără ele primești `context deadline exceeded`, care pare o problemă de rețea, dar e TLS.

Opțional, ca test de conectivitate: `etcdctl ... endpoint health` / `member list -w table`.

## 3. Restore
```bash
# (opțional, mai curat) oprești apiserver-ul ca să nu scrie în timpul restore-ului
mv /etc/kubernetes/manifests/kube-apiserver.yaml /root/

# 1) restaurezi într-un director NOU (trebuie să nu existe)
etcdutl snapshot restore /opt/etcd-backup.db --data-dir /var/lib/etcd-restore

# 2) îi spui pod-ului etcd să folosească noul director
vim /etc/kubernetes/manifests/etcd.yaml
```
În `etcd.yaml` schimbi **doar `hostPath`** al volumului `etcd-data`:
```yaml
  volumes:
  - hostPath:
      path: /var/lib/etcd-restore     # era /var/lib/etcd
      type: DirectoryOrCreate
    name: etcd-data
```
**De ce doar hostPath:** în container directorul rămâne montat tot la `/var/lib/etcd`, deci `--data-dir` și
`volumeMounts` rămân neschimbate. Dacă schimbi `--data-dir`, trebuie schimbat și `mountPath`. Nepotrivirea dintre ele
e cea mai frecventă greșeală.

```bash
# 3) pui apiserver-ul înapoi (dacă l-ai mutat)
mv /root/kube-apiserver.yaml /etc/kubernetes/manifests/

# 4) aștepți să recreeze kubelet static pod-urile (30–90 s)
watch crictl ps            # etcd și kube-apiserver trebuie să fie Running
```

## 4. Verificare
```bash
k get pods -A              # obiectele create DUPĂ snapshot trebuie să fi dispărut
k -n kube-system get pod -l component=etcd
```

## 5. Când nu pornește
| Simptom | Cauză probabilă |
|---|---|
| `etcdutl restore`: `data-dir already exists` | directorul există → alege alt nume |
| etcd nu apare în `crictl ps` | YAML invalid în manifest → `crictl ps -a`, `journalctl -u kubelet -n 50` |
| etcd pornește cu datele vechi | ai schimbat `--data-dir`/`mountPath`, nu `hostPath` (sau invers, doar pe unul) |
| `kubectl` nu răspunde câteva minute | normal: apiserver-ul așteaptă etcd. Urmărește cu `crictl ps` |
| Pod-ul etcd vechi apare încă în `kubectl` | mirror pod vechi, dispare după ce kubelet se sincronizează |

## 6. Capcane de examen
- Rulezi pe **nodul control plane**, nu pe jump host (`ssh` + `sudo -i`).
- Salvezi **exact** la path-ul din enunț. Checker-ul caută acolo.
- `ETCDCTL_API=3` nu mai e necesar (e implicit de la 3.4), dar nu strică.
- Dacă enunțul îți dă certificate anume (ex. `apiserver-etcd-client.crt`), folosește-le pe acelea.
- Restore-ul nu are nevoie de `--endpoints` sau certificate: e operație locală pe fișier.
