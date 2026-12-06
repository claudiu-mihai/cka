# Soluție: Ingress → Gateway API

```bash
k -n gw get ingress web-ingress -o yaml       # notează host, paths, backends
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: { name: web-gateway, namespace: gw }
spec:
  gatewayClassName: cka-gateway-class
  listeners:
    - name: http
      protocol: HTTP
      port: 80
      hostname: shop.cka.local
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: { name: web-route, namespace: gw }
spec:
  parentRefs:
    - name: web-gateway
  hostnames: [shop.cka.local]
  rules:
    - matches: [{ path: { type: PathPrefix, value: /api } }]
      backendRefs: [{ name: shop-api, port: 8080 }]
    - matches: [{ path: { type: PathPrefix, value: / } }]
      backendRefs: [{ name: shop-web, port: 80 }]
```
```bash
k apply -f gw.yaml
k -n gw delete ingress web-ingress
k -n gw get gateway,httproute
```

**Modelul Gateway API (rolurile):**
- **GatewayClass** (cluster-scoped) — ce controller implementează (ca IngressClass). Infra provider.
- **Gateway** — „load balancer-ul”: listeners (port, protocol, hostname, TLS). Cluster operator.
- **HTTPRoute** — regulile de rutare, atașate la Gateway prin `parentRefs`. Dezvoltatorii aplicației.

**Diferențe față de Ingress:** match pe header/metodă/query, traffic splitting cu `weight` pe backendRefs,
rute cross-namespace (cu `ReferenceGrant`), filtre (redirect, rewrite, header modifier) standardizate — fără adnotări
specifice controllerului.

**TLS:** listener `protocol: HTTPS`, `tls: { mode: Terminate, certificateRefs: [{ name: <secret> }] }`.
