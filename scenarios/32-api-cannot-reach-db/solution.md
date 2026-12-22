# Soluție: default-deny egress blochează DNS

```bash
k -n finance exec api -- wget -qO- -T3 http://db           # bad address 'db'
k -n finance get svc db                                     # ClusterIP 10.96.x.y
k -n finance exec api -- wget -qO- -T3 http://10.96.x.y     # merge → conectivitatea e OK, DNS-ul nu
k -n finance get netpol
#   default-deny-all  → toate podurile, Ingress + Egress
#   allow-api-to-db   → egress api → db:80 … dar nimic către CoreDNS:53

k -n kube-system get pods -l k8s-app=kube-dns --show-labels  # label k8s-app=kube-dns
k get ns kube-system --show-labels                          # kubernetes.io/metadata.name=kube-system
```

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-dns, namespace: finance }
spec:
  podSelector: {}                 # toate podurile din finance pot rezolva nume (sau: app: api)
  policyTypes: [Egress]
  egress:
    - to:
        - namespaceSelector: { matchLabels: { kubernetes.io/metadata.name: kube-system } }
          podSelector:       { matchLabels: { k8s-app: kube-dns } }   # ACELAȘI element → AND
      ports:
        - { protocol: UDP, port: 53 }
        - { protocol: TCP, port: 53 }
```

```bash
k apply -f allow-dns.yaml
k -n finance exec api -- wget -qO- -T3 http://db            # Welcome to nginx
```

**De ce:** când o politică selectează un pod cu `policyTypes: [Egress]`, tot egress-ul care nu e permis
explicit e blocat, **inclusiv DNS**. Orice default-deny pe egress trebuie însoțit de o regulă pentru DNS.

**Capcane:**
- `namespaceSelector` și `podSelector` în **același** element `- ` înseamnă AND („podurile kube-dns din kube-system”).
  Ca elemente separate (`- namespaceSelector…` și `- podSelector…`) înseamnă OR: tot kube-system *sau*
  podurile cu k8s-app=kube-dns din finance (care nu există).
- DNS folosește UDP **și** TCP (TCP pentru răspunsuri mari). Pune-le pe amândouă.
- Portul în politică e cel al **podului** CoreDNS (53), nu al Service-ului. Politicile se aplică după DNAT,
  pe IP-ul podului, nu pe ClusterIP.
