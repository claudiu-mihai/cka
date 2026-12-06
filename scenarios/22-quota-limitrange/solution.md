# Soluție: ResourceQuota + LimitRange

```bash
k -n team-a get deploy,rs,pods
k -n team-a describe rs -l app=worker | grep -A3 Events
#  Error creating: pods "worker-..." is forbidden: failed quota: legacy-quota:
#  must specify limits.memory for: worker; requests.cpu for: worker
```
```yaml
apiVersion: v1
kind: LimitRange
metadata: { name: defaults, namespace: team-a }
spec:
  limits:
    - type: Container
      defaultRequest: { cpu: 100m, memory: 64Mi }   # requests implicite
      default:        { cpu: 200m, memory: 128Mi }  # limits implicite
```
```bash
k apply -f lr.yaml
k -n team-a create quota team-a-quota --hard=pods=5,requests.cpu=1,limits.memory=1Gi
k -n team-a rollout restart deploy worker      # sau aștepți retry-ul RS
k -n team-a get pods
k -n team-a describe quota                     # Used vs Hard
```

**Cauza:** cota `legacy-quota` (deja existentă) are `requests.cpu` și `limits.memory` → **orice** pod nou trebuie să le
declare, altfel e respins la admission. LimitRange-ul le completează automat (admission controller `LimitRanger`
rulează înaintea `ResourceQuota`).

**De reținut:**
- În LimitRange: `default` = **limits**, `defaultRequest` = **requests** (confuzie clasică). `max`/`min` = plafoane.
- Quota se aplică doar la creare; podurile existente nu sunt afectate.
- 3 poduri × 100m = 300m ≤ 1 CPU; 3 × 128Mi ≤ 1Gi → încape sub ambele cote.
