# Soluție: Kustomize

```bash
cd ~/devbox/cka/work/09-kustomize
mkdir -p overlays/prod
cat > overlays/prod/kustomization.yaml <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
  - namespace.yaml
namespace: kprod
namePrefix: prod-
labels:
  - pairs:
      env: prod
    includeSelectors: true      # pune label-ul și în selector + template
replicas:
  - name: web                   # numele din base (fără prefix)
    count: 3
configMapGenerator:
  - name: app-config
    behavior: merge
    literals:
      - LOG_LEVEL=warn
EOF
k create ns kprod --dry-run=client -o yaml > overlays/prod/namespace.yaml

k kustomize overlays/prod            # verifică întâi output-ul
k apply -k overlays/prod
k -n kprod get deploy,svc,cm
```

**De ce:** Kustomize = YAML pur + transformări declarative; nu există template-uri (spre deosebire de Helm).
`k apply -k` = `k kustomize | k apply -f -`.

**De reținut:**
- `commonLabels` e deprecated → `labels` cu `includeSelectors: true` (sau `false` dacă vrei doar metadata).
- ConfigMap-urile generate primesc un sufix hash; Kustomize actualizează automat referințele din Deployment
  → schimbarea config-ului provoacă un rollout. De asta nu scrii numele cu hash de mână.
- `behavior: merge|replace|create` pentru generatoare din overlay.
- Patch-uri: `patches: - path: patch.yaml` (strategic merge) sau `target:` + JSON6902.
- Selectorul unui Deployment e imutabil: dacă adaugi label în selector la un deployment existent, trebuie recreat.
