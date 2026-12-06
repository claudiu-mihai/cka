# Soluție: CRD

```bash
cd ~/devbox/cka/work/10-crd
k apply -f backup-crd.yaml
k get crd backups.ops.cka.io
k api-resources | grep -i backup          # bk  ops.cka.io/v1  true  Backup
k explain backup.spec                     # schedule, retentionDays, target

k create ns ops
cat <<'EOF' | k apply -f -
apiVersion: ops.cka.io/v1
kind: Backup
metadata:
  name: nightly
  namespace: ops
spec:
  schedule: "0 2 * * *"
  retentionDays: 7
  target: data-pvc
EOF
k -n ops get bk

k get crd -o custom-columns=NAME:.metadata.name,GROUP:.spec.group --no-headers \
  | awk '$2=="gateway.networking.k8s.io"{print $1}' > gateway-crds.txt
# sau: k get crd -o name | grep gateway.networking.k8s.io | cut -d/ -f2
cat gateway-crds.txt
```

**De ce:** un CRD extinde API-ul: după instalare, apiserver-ul servește `/apis/ops.cka.io/v1/.../backups`,
validează cu schema OpenAPI (încearcă `retentionDays: 90` → respins de `maximum: 30`). Un **operator** =
CRD + controller care reconciliază resursele (ex: cert-manager, Prometheus operator).

**De reținut pentru examen:**
- `k get crd`, `k api-resources --api-group=<grup>`, `k explain <kind>.spec --recursive`
- Numele CRD = `<plural>.<group>`; `cron` trebuie pus între ghilimele în YAML (`*` e caracter special).
- Ștergerea unui CRD șterge **toate** resursele de acel tip.
