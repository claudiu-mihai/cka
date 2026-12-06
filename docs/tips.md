# CKA — trucuri pentru examen (v1.35)

Teoria pe tot curriculumul: [teorie.md](teorie.md).

## Primele 2 minute din examen
```bash
alias k=kubectl                       # de obicei e deja setat
export do="--dry-run=client -o yaml"  # k run x --image=y $do > x.yaml
export now="--force --grace-period 0" # k delete pod x $now
source <(kubectl completion bash); complete -o default -F __start_kubectl k
```
`~/.vimrc`:
```
set expandtab tabstop=2 shiftwidth=2 number
```

## Reguli de aur
- **Fiecare întrebare are context propriu** → copiază și rulează comanda `kubectl config use-context ...` / `ssh <nod>`
  de la începutul întrebării. Cea mai frecventă cauză de puncte pierdute.
- Ai ~7 min / întrebare. Peste 10 min blocat → flag și treci mai departe. Prag de trecere: **66%**.
- Imperativ întâi, YAML doar când trebuie: `k run`, `k create deploy|svc|cm|secret|sa|role|rolebinding|ingress|job|cronjob|quota|priorityclass`, `k expose`, `k set image|resources|serviceaccount`, `k scale`, `k autoscale`, `k label`, `k annotate`, `k taint`.
- `k explain <res>.spec.x --recursive | less` în loc de căutat în docs.
- Taints & tolerations: vezi [tolerations.md](tolerations.md).
- RBAC (roles, bindings, `auth can-i`, CSR): vezi [rbac.md](rbac.md).
- Docs permise: kubernetes.io/docs, kubernetes.io/blog, helm.sh/docs, gateway-api.sigs.k8s.io. Caută cu Ctrl+F în pagini.
- Copy/paste în terminalul examenului: **Ctrl+Shift+C / Ctrl+Shift+V**.
- Pe noduri: `sudo -i` după `ssh`. Ieși cu `exit` înapoi pe jump host înainte de întrebarea următoare.
- Fișiere de output: exact ce se cere, fără header (`--no-headers`, `-o jsonpath`, `-o name | cut -d/ -f2`).

## Unde te uiți când ceva e stricat
| Simptom | Primele comenzi |
|---|---|
| Nod NotReady | `ssh nod`, `systemctl status kubelet`, `journalctl -u kubelet -n 50`, `/var/lib/kubelet/config.yaml` |
| kubectl nu răspunde | `crictl ps -a`, `crictl logs <id>`, `/etc/kubernetes/manifests/`, `/var/log/pods/` |
| Pod Pending | `k describe pod` → Events (FailedScheduling: taints, selector, resurse, PVC) |
| CrashLoopBackOff | `k logs <pod> -p`, `k describe pod` (command, probe, OOMKilled) |
| ImagePullBackOff | `k describe pod` (tag greșit, registry, imagePullSecrets) |
| Service nu merge | `k get ep/endpointslices`, selector vs labels, targetPort, NetworkPolicy |
| DNS | `k -n kube-system get pods -l k8s-app=kube-dns`, cm coredns, `nslookup` din busybox |
| PVC Pending | storageClassName, accessModes, capacitate, `WaitForFirstConsumer` |
| Deployment fără poduri | `k describe rs` (quota, admission, SA lipsă) |
| Pod Pending, NODE `<none>`, **fără evenimente** | kube-scheduler: `k -n kube-system get pods`, `crictl ps -a`, manifest |
| RS fără poduri / Deployment fără RS, fără evenimente | kube-controller-manager: flaguri (`--controllers`), loguri |
| Service are endpoints, dar ClusterIP nu răspunde | kube-proxy: pods + logs, cm `kube-proxy`, apoi `rollout restart ds` |
| `bad address` după un default-deny | egress spre kube-dns UDP+TCP 53 lipsește din NetworkPolicy |
| kubelet `203/EXEC` | binar greșit în `ExecStart` → `systemctl cat kubelet`, `daemon-reload` |

## Path-uri de memorat
- `/etc/kubernetes/manifests/` — static pods (apiserver, etcd, scheduler, controller-manager)
- `/etc/kubernetes/pki/` (+ `etcd/`) — certificate
- `/var/lib/kubelet/config.yaml` — config kubelet; `/etc/kubernetes/kubelet.conf` — kubeconfig kubelet
- `/usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf` — drop-in systemd (→ `systemctl daemon-reload`)
- `/etc/cni/net.d/` — config CNI; `/opt/cni/bin/` — binare CNI
- `/etc/containerd/config.toml` — runtime (`SystemdCgroup = true`)

## etcd (3.6)
Pas cu pas: [etcd.md](etcd.md).
```bash
etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /opt/x.db
etcdutl snapshot status /opt/x.db -w table
etcdutl snapshot restore /opt/x.db --data-dir /var/lib/etcd-new    # apoi schimbi hostPath în etcd.yaml
```

## kubeadm
```bash
kubeadm token create --print-join-command            # pe control plane → comanda pentru worker
kubeadm certs check-expiration ; kubeadm certs renew all
# upgrade control plane:  apt-mark unhold kubeadm && apt-get install kubeadm=1.35.x-* && apt-mark hold kubeadm
kubeadm upgrade plan ; kubeadm upgrade apply v1.35.x
k drain <cp> --ignore-daemonsets ; apt-get install kubelet=... kubectl=... ; systemctl daemon-reload ; systemctl restart kubelet ; k uncordon <cp>
# worker: upgrade kubeadm → kubeadm upgrade node → drain → kubelet+kubectl → restart → uncordon
```

## jsonpath / custom-columns / sort
```bash
k get pods -A -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.nodeName}{"\n"}{end}'
k get nodes -o custom-columns=NAME:.metadata.name,IP:.status.addresses[0].address
k get pods --sort-by=.metadata.creationTimestamp
k get pv --sort-by=.spec.capacity.storage
k get events -A --sort-by=.lastTimestamp
```
