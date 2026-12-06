# Soluție: ConfigMap & Secret

```bash
k -n config create cm app-settings --from-literal=MODE=production --from-literal=PORT=8080
k -n config create secret generic db-creds --from-literal=username=admin --from-literal='password=S3cr3t!pass'
k -n config run app --image=busybox:1.37 --dry-run=client -o yaml -- sleep 3600 > pod.yaml
```
```yaml
apiVersion: v1
kind: Pod
metadata: { name: app, namespace: config }
spec:
  containers:
    - name: app
      image: busybox:1.37
      args: [sleep, "3600"]
      envFrom:
        - configMapRef: { name: app-settings }
      env:
        - name: DB_USER
          valueFrom:
            secretKeyRef: { name: db-creds, key: username }
      volumeMounts:
        - { name: db, mountPath: /etc/db, readOnly: true }
  volumes:
    - name: db
      secret: { secretName: db-creds }
```
```bash
k apply -f pod.yaml
k -n config exec app -- env | grep -E 'MODE|PORT|DB_USER'
k -n config exec app -- ls /etc/db

k -n config get secret legacy-token -o jsonpath='{.data.token}' | base64 -d > ~/devbox/cka/work/18-configmap-secret/token.txt
```

**De reținut:**
- Secretele sunt doar **base64** (encoding, nu criptare). Criptarea „at rest” în etcd = `EncryptionConfiguration` pe apiserver.
- Env vars se citesc **la pornire** — modificarea CM/Secret nu le actualizează; volumele montate da (după ~1 min),
  cu excepția `subPath`.
- `envFrom` → toate cheile; `env.valueFrom` → o cheie. `optional: true` dacă resursa poate lipsi.
- Pe Mac `base64 -d` = `base64 -D` pe macOS vechi; în nodurile Linux merge `-d`.
