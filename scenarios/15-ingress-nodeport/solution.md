# Soluție: NodePort + Ingress

```bash
k -n expose expose deploy catalog --name catalog-np --type NodePort --port 80 $do > np.yaml
vim np.yaml                    # sub ports: adaugă  nodePort: 30081
k apply -f np.yaml
#  (alternativ: k create service nodeport catalog-np --tcp=80:80 --node-port=30081 — dar selectorul
#   generat e app=catalog-np; trebuie corectat la app=catalog)

k -n expose expose deploy catalog --name catalog --port 8080 --target-port http

k -n expose create ingress catalog-ingress --class=nginx \
  --rule="catalog.cka.local/catalog*=catalog:8080"
k -n expose get ingress catalog-ingress -o yaml | grep -A8 rules

k get nodes -o wide            # InternalIP
k -n expose run t --rm -it --image=busybox:1.37 --restart=Never -- wget -qO- <InternalIP>:30081
```

**De reținut:**
- NodePort range implicit: **30000–32767**. Portul se deschide pe **toate** nodurile (kube-proxy).
- `port` (serviciu) / `targetPort` (container, număr sau nume) / `nodePort` (pe nod).
- `--rule="host/path*=svc:port"` → `*` la final = `pathType: Prefix`; fără `*` = `Exact`.
- Ingress fără controller instalat nu face nimic — e doar o resursă. `ingressClassName` alege controllerul.
- În kind, portul 30081 nu e mapat pe Mac (doar 30080) — de aceea testăm din cluster.
