# Soluție: HPA

```bash
k -n autoscale autoscale deploy web --min 2 --max 6 --cpu-percent 50 --dry-run=client -o yaml > hpa.yaml
vim hpa.yaml
```
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: { name: web, namespace: autoscale }
spec:
  scaleTargetRef: { apiVersion: apps/v1, kind: Deployment, name: web }
  minReplicas: 2
  maxReplicas: 6
  metrics:
    - type: Resource
      resource:
        name: cpu
        target: { type: Utilization, averageUtilization: 50 }
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
```
```bash
k apply -f hpa.yaml
k -n autoscale get hpa -w           # TARGETS cpu: 0%/50% (după ~30-60s)
```

**De ce `<unknown>`?** Cele mai frecvente cauze: metrics-server lipsește/nu e ready, sau **podurile nu au
`resources.requests.cpu`** — utilizarea % se calculează față de request. Fără request, HPA nu poate calcula.

**De reținut:**
- `autoscaling/v2` = metrics list (cpu, memory, custom); `v1` doar `targetCPUUtilizationPercentage`.
- Formula: `desired = ceil(current * currentMetric / targetMetric)`.
- `behavior.scaleDown.stabilizationWindowSeconds` implicit 300s; scaleUp implicit 0.
- Test de încărcare: `k run load --image=busybox:1.37 -- sh -c "while true; do wget -qO- http://web.autoscale; done"`
  (necesită și un Service).
