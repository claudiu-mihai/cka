# Soluție: kube-apiserver static pod stricat

```bash
cka ssh cka-control-plane
crictl ps -a | grep kube-apiserver          # Exited / restartează în buclă
crictl logs $(crictl ps -a --name kube-apiserver -q | head -1) 2>&1 | tail
#  "open /etc/kubernetes/pki/sa-pub.key: no such file"   → prima greșeală
ls /etc/kubernetes/pki/                      # există sa.pub, nu sa-pub.key
vim /etc/kubernetes/manifests/kube-apiserver.yaml
#  --service-account-key-file=/etc/kubernetes/pki/sa.pub
# după repornire, logurile arată: "dial tcp 127.0.0.1:2380 ... connection refused / transport"
#  2380 = portul peer al etcd. Clienții (apiserver) folosesc 2379:
#  --etcd-servers=https://127.0.0.1:2379
watch crictl ps                             # apiserver Running
```

**De ce:** componentele control plane (apiserver, etcd, scheduler, controller-manager) sunt **static pods**:
kubelet citește direct `/etc/kubernetes/manifests/` și repornește podul la fiecare modificare a fișierului.

**Capcane importante:**
- **Nu face backup în același director** (`cp kube-apiserver.yaml kube-apiserver.yaml.bak` în manifests/):
  kubelet încearcă să ruleze și fișierul de backup → două apiserver-e pe același port. Mută backup-ul în `/root/`.
- Dacă YAML-ul e invalid, nu apare niciun container — atunci uită-te în `journalctl -u kubelet | grep apiserver`.
- Porturi de reținut: etcd 2379 (client) / 2380 (peer), apiserver 6443, kubelet 10250,
  scheduler 10259, controller-manager 10257.
- După fix, poate dura 30–60s; `crictl ps` e mai rapid de urmărit decât `kubectl`.
