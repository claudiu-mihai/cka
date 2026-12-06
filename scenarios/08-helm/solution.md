# Soluție: Helm

```bash
cd ~/devbox/cka/work/08-helm
helm show values ./webapp

helm install webapp ./webapp -n web --create-namespace \
  --set replicaCount=3 --set service.type=NodePort --set service.nodePort=30080

helm upgrade webapp ./webapp -n web --reuse-values --set image.tag=1.27-alpine
helm get values webapp -n web          # USER-SUPPLIED VALUES: toate 4

helm ls -A
helm history old-api -n legacy         # rev 2 = imaginea stricată
helm rollback old-api 1 -n legacy      # creează revizia 3 (= conținutul rev 1)
k -n legacy get pods
```

**De reținut:**
- `helm upgrade` **fără** `--reuse-values` și fără `-f`/`--set` resetează la valorile implicite din chart
  → ai pierde replicile 3 și NodePort. Capcană clasică.
- Alternativa robustă: un fișier `values-prod.yaml` și `-f values-prod.yaml` la install și upgrade.
- Cu repo: `helm repo add X url && helm repo update && helm search repo X && helm install r X/chart --version 1.2.3`.
- `helm template` randează local YAML-ul fără să instaleze — util ca să vezi ce va crea.
- Rollback-ul **nu** șterge istoria: creează o revizie nouă.
