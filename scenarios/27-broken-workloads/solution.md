# Soluție: patru workload-uri stricate, patru cauze diferite

```bash
k -n storefront get pods
# catalog-…   ImagePullBackOff            → imagine greșită
# cart-…      CreateContainerConfigError  → referință la ConfigMap/Secret invalidă
# checkout-…  Running, RESTARTS crește    → livenessProbe pică
# payments-…  CrashLoopBackOff            → procesul principal iese

# 1. catalog
k -n storefront describe pod -l app=catalog | grep -i failed      # "nginx:1.27-alpne ... not found"
k -n storefront set image deploy/catalog web=nginx:1.27-alpine

# 2. cart
k -n storefront describe pod -l app=cart | tail -3                # couldn't find key REDIS_HOST in ConfigMap storefront/cart-config
k -n storefront get cm cart-config -o yaml                         # cheia e redis_host (lowercase)
k -n storefront edit deploy cart                                   # configMapKeyRef.key: redis_host

# 3. checkout
k -n storefront describe pod -l app=checkout | grep -i liveness    # Liveness probe failed: ... :8080 connection refused
k -n storefront edit deploy checkout                               # livenessProbe.httpGet.port: 80

# 4. payments
k -n storefront logs deploy/payments --previous                    # sh: sleeep: not found
k -n storefront edit deploy payments                               # command: ["sh","-c","sleep 3600"]

cat > ~/devbox/cka/work/27-broken-workloads/causes.txt <<'TXT'
catalog: image tag typo nginx:1.27-alpne
cart: configMapKeyRef key REDIS_HOST does not exist (key is redis_host)
checkout: livenessProbe on port 8080, nginx listens on 80
payments: command typo sleeep -> container exits
TXT
```

**De ce.** Tabelul de memorat:

| STATUS | Unde te uiți | Cauze tipice |
|---|---|---|
| `ImagePullBackOff` / `ErrImagePull` | `describe` → Events | tag/nume greșit, registry privat fără `imagePullSecrets` |
| `CreateContainerConfigError` | `describe` → Events | ConfigMap/Secret sau cheie lipsă |
| `CrashLoopBackOff` | `logs --previous` | command/args greșite, config app, OOMKilled (`describe` → Last State) |
| Running + RESTARTS crește | `describe` → „Liveness probe failed” | probe pe port/path greșit, `initialDelaySeconds` prea mic |
| Running, 0/1 READY | `describe` → „Readiness probe failed” | readinessProbe greșit → podul nu intră în Endpoints |

**Capcane:**
- `kubectl logs` fără `--previous` arată containerul *nou*, care adesea nu are încă loguri.
- Cheile din ConfigMap sunt case-sensitive.
- Modificarea unui ConfigMap nu repornește podurile. Modificarea template-ului din Deployment le repornește.
