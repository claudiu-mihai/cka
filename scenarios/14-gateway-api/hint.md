Indiciu: `k explain gateway.spec.listeners` și `k explain httproute.spec.rules`. Echivalențe:
Ingress `pathType: Prefix` → HTTPRoute `matches.path.type: PathPrefix`; `backend.service` → `backendRefs` (name + port).
Docs (permise la examen): kubernetes.io/docs/concepts/services-networking/gateway/
