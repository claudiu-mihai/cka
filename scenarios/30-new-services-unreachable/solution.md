# Soluție: kube-proxy nu pornește (cale greșită în ConfigMap)

```bash
k -n edge get svc,endpointslices            # endpoints există → selectorul e OK
k run t --rm -it --image=busybox:1.37 --restart=Never -- wget -qO- -T3 http://echo.edge   # timeout

k -n kube-system get pods -l k8s-app=kube-proxy             # CrashLoopBackOff
k -n kube-system logs -l k8s-app=kube-proxy --tail=3
#   "stat /var/lib/kube-proxy/kubeconfig.yaml: no such file or directory"

# de unde vine config-ul?
k -n kube-system get ds kube-proxy -o yaml | grep -B2 -A6 volumeMounts
#   /var/lib/kube-proxy ← configMap kube-proxy (cheile: config.conf, kubeconfig.conf)
k -n kube-system get cm kube-proxy -o yaml | grep kubeconfig
#   kubeconfig: /var/lib/kube-proxy/kubeconfig.yaml   ← fișierul montat se numește kubeconfig.conf
k -n kube-system edit cm kube-proxy
#   kubeconfig: /var/lib/kube-proxy/kubeconfig.conf

# ConfigMap modificat ≠ pod repornit. kube-proxy citește config-ul doar la start:
k -n kube-system rollout restart ds kube-proxy
k -n kube-system rollout status ds kube-proxy
k run t --rm -it --image=busybox:1.37 --restart=Never -- wget -qO- -T3 http://echo.edge   # Welcome to nginx

echo 'kube-proxy: config.conf in ConfigMap kube-proxy references kubeconfig.yaml, mounted file is kubeconfig.conf' \
  > ~/devbox/cka/work/30-new-services-unreachable/cause.txt
```

**De ce „serviciile vechi merg”:** kube-proxy nu face proxy pe date. El scrie reguli iptables/nftables pe
fiecare nod, după Services și EndpointSlices. Regulile vechi rămân în kernel, deci serviciile existente merg.
Doar ce s-a schimbat de când kube-proxy nu mai rulează (servicii noi, poduri noi) nu e programat.

Verificare pe nod: `iptables-save | grep echo` (sau `nft list ruleset | grep echo`) nu întoarce nimic înainte de fix
și întoarce reguli după fix.

**Lanțul de troubleshooting pentru Service:**
1. Există endpoints? Dacă nu, problema e la selector, labels sau readiness (scenariul 05).
2. Merge direct pe IP-ul podului (`wget <podIP>:port`)? Dacă nu, problema e la aplicație, la `targetPort` sau la o NetworkPolicy.
3. Merge pe IP-ul podului, dar nu pe ClusterIP? Atunci problema e la kube-proxy.
4. Merge pe ClusterIP, dar nu pe nume? Atunci problema e la DNS / CoreDNS (scenariul 03).

**De știut:** un kube-proxy care nu ajunge la API server (port sau server greșit în `kubeconfig.conf`) *nu*
intră în CrashLoop. La verbozitatea implicită rămâne tăcut la „Waiting for caches to sync”. Dacă vezi doar linia
asta, verifică `server:` din kubeconfig.
