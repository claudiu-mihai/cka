# Soluție: static pod

```bash
k run static-web --image=nginx:1.27-alpine --labels=tier=static --port=80 $do > static-web.yaml
cat static-web.yaml                                   # copiază conținutul

cka ssh cka-worker2                                   # examen: ssh cka-worker2; sudo -i
grep staticPodPath /var/lib/kubelet/config.yaml       # /etc/kubernetes/manifests
cat > /etc/kubernetes/manifests/static-web.yaml       # lipește YAML-ul, Ctrl-D
exit

k get pods -o wide | grep static-web                  # static-web-cka-worker2 (sufix = numele nodului)

k -n kube-system get pods -o wide | grep scheduler    # pe cka-control-plane
echo cka-control-plane > ~/devbox/cka/work/21-static-pod/scheduler-node.txt
echo /etc/kubernetes/manifests/kube-scheduler.yaml > ~/devbox/cka/work/21-static-pod/scheduler-manifest.txt
```

**De reținut:**
- Static pod = gestionat direct de **kubelet** din fișier, fără API server. Apare în API ca „mirror pod”
  cu sufixul `-<nod>`, read-only.
- `k delete pod static-web-cka-worker2` → reapare imediat. Singura cale de ștergere: ștergi fișierul de pe nod.
- Nu poți folosi ConfigMap/Secret/SA în static pods (nu există API la pornire).
- Cum recunoști un static pod: `ownerReferences.kind: Node`, sau sufixul cu numele nodului.
