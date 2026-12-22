# Soluție: CoreDNS

```bash
k -n kube-system get deploy,pods -l k8s-app=kube-dns
k -n kube-system describe pod -l k8s-app=kube-dns | grep -A3 -i image   # ErrImagePull  :v1.13.99
k -n kube-system rollout history deploy coredns
k -n kube-system rollout undo deploy coredns          # sau: k set image deploy/coredns coredns=<tag corect>

k -n kube-system get cm coredns -o yaml | grep kubernetes   # "kubernetes cluster.locl"
k -n kube-system edit cm coredns                      # → kubernetes cluster.local in-addr.arpa ip6.arpa
k -n kube-system rollout restart deploy coredns       # sau așteaptă plugin-ul reload (~30s)

k -n kube-system get svc kube-dns -o jsonpath='{.spec.clusterIP}' > ~/devbox/cka/work/03-cluster-dns-broken/dns-ip.txt

k -n dns-test run t --rm -it --image=busybox:1.37 --restart=Never -- nslookup web.dns-test.svc.cluster.local
```

**De ce:** podurile primesc în `/etc/resolv.conf` `nameserver <ClusterIP kube-dns>` (setat de kubelet din
`clusterDNS` în `/var/lib/kubelet/config.yaml`). În spate răspunde CoreDNS, configurat prin Corefile.

**Capcane:** `rollout undo` repară imaginea, dar nu și ConfigMap-ul (CM nu e versionat de Deployment).
Verifică întotdeauna ambele. Numele serviciului e `kube-dns` chiar dacă software-ul e CoreDNS.
Formatul FQDN: `<svc>.<ns>.svc.cluster.local`; pentru pod: `<ip-cu-liniuțe>.<ns>.pod.cluster.local`.
