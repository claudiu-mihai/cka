# Soluție: NetworkPolicy

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny-ingress, namespace: netpol-app }
spec:
  podSelector: {}            # toate podurile din namespace
  policyTypes: [Ingress]     # fără secțiune ingress → nimic permis
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: backend-allow, namespace: netpol-app }
spec:
  podSelector: { matchLabels: { app: backend } }
  policyTypes: [Ingress]
  ingress:
    - from:
        - podSelector: { matchLabels: { app: frontend } }          # element 1
        - namespaceSelector: { matchLabels: { team: monitoring } } # element 2  (OR)
      ports:
        - { protocol: TCP, port: 80 }
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: db-allow, namespace: netpol-app }
spec:
  podSelector: { matchLabels: { app: db } }
  policyTypes: [Ingress]
  ingress:
    - from: [{ podSelector: { matchLabels: { app: backend } } }]
      ports: [{ protocol: TCP, port: 80 }]
```
```bash
k apply -f netpol.yaml
k -n netpol-app run t --rm -it --image=busybox:1.37 --labels=app=frontend --restart=Never -- wget -qO- -T3 <IP backend>
```

**Regulile de aur:**
- Politicile sunt **aditive** (allow-list). Un pod selectat de *orice* politică Ingress devine „izolat”:
  primește doar ce permite reunirea politicilor.
- `podSelector` simplu în `from` = **doar namespace-ul politicii**.
- AND vs OR — cea mai frecventă greșeală:
  ```yaml
  - from:
    - namespaceSelector: {...}
      podSelector: {...}       # AND: poduri X din namespace-uri Y
  - from:
    - namespaceSelector: {...}
    - podSelector: {...}       # OR
  ```
- Selector după numele namespace-ului: label-ul automat `kubernetes.io/metadata.name: <ns>`.
- Egress default deny îți taie și DNS-ul → permite UDP/TCP 53 către kube-system.
- Merge doar dacă CNI-ul implementează NetworkPolicy (Calico, Cilium — da; flannel simplu — nu).
