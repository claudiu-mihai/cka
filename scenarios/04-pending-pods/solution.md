# Soluție: Pending

```bash
k -n shop describe pod -l app=api | grep -A5 Events
# 0/3 nodes are available: 1 node(s) had untolerated taint {maintenance: planned}, 
#   2 node(s) didn't match Pod's node affinity/selector ... Insufficient memory

k label node cka-worker disktype=ssd                       # 1. nodul trebuie să aibă label-ul cerut
k describe node cka-worker | grep Taints                   # maintenance=planned:NoSchedule
k -n shop edit deploy api
```
```yaml
    spec:
      tolerations:                                         # 2. toleranță (nu ștergem taint-ul)
      - key: maintenance
        operator: Equal
        value: planned
        effect: NoSchedule
      containers:
      - resources:
          requests: { cpu: 50m, memory: 64Mi }             # 3. 32Gi nu încape pe niciun nod
```
```bash
k -n shop get pods -o wide -w
```

**De ce:** scheduler-ul filtrează nodurile (nodeSelector/affinity, taints, resurse) și apoi le punctează.
Pending + 0 noduri potrivite = problemă de filtrare; mesajul FailedScheduling spune exact care filtru.

**De reținut:**
- Taint-ul respinge, toleranța doar *permite* — nu atrage podul spre nod (pentru asta: nodeSelector/affinity).
- `requests` contează pentru scheduling, `limits` nu. Capacitatea: `k describe node` → Allocatable / Allocated resources.
- Shortcut taint: `k taint node X key=val:NoSchedule` / scoatere cu `key-` la final.
