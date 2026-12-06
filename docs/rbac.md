# RBAC — rapid la examen (v1.35)

## 1. Modelul: CINE poate face CE, UNDE
- **Role / ClusterRole** = CE (verbs + resources). Nu spune cui se aplică.
- **RoleBinding / ClusterRoleBinding** = CINE (user, group, serviceaccount) primește rolul și UNDE.

| Rol | Binding | Efect |
|---|---|---|
| Role | RoleBinding | permisiuni într-un singur namespace |
| ClusterRole | RoleBinding | ClusterRole reutilizat, dar aplicat **doar în namespace-ul binding-ului** |
| ClusterRole | ClusterRoleBinding | permisiuni în toate namespace-urile + resurse cluster-scoped (nodes, pv, ns) |
| Role | ClusterRoleBinding | ❌ imposibil |

**De ce contează:** binding-ul decide aria de acțiune. Enunțul „în toate namespace-urile” sau resurse ca `nodes`/`pv` → ClusterRoleBinding.
RBAC e **doar aditiv**: nu există „deny”, permisiunile se adună.

## 2. Imperativ (aproape tot se face fără YAML)
```bash
k create sa app -n dev

k create role pod-reader -n dev --verb=get,list,watch --resource=pods
k create role dep-mgr    -n dev --verb=create,update,delete --resource=deployments.apps
k create role one-pod    -n dev --verb=get --resource=pods --resource-name=web
k create role logs       -n dev --verb=get --resource=pods/log     # subresource separată
k create role exec       -n dev --verb=create --resource=pods/exec  # exec = create pe pods/exec

k create clusterrole node-reader --verb=get,list,watch --resource=nodes
k create clusterrole health      --verb=get --non-resource-url=/healthz   # doar la ClusterRole

k create rolebinding rb -n dev --role=pod-reader --serviceaccount=dev:app
k create rolebinding rb -n dev --role=pod-reader --user=jane --group=devs
k create rolebinding rb -n dev --clusterrole=view --serviceaccount=dev:app
k create clusterrolebinding crb --clusterrole=node-reader --serviceaccount=dev:app
```
⚠️ `--serviceaccount=<namespace>:<nume>`, cu **două puncte**. Fără namespace, comanda dă eroare.

## 3. Testezi ÎNTOTDEAUNA cu `auth can-i`
```bash
k auth can-i list pods -n dev --as=system:serviceaccount:dev:app   # yes/no
k auth can-i create deployments -n dev --as=jane
k auth can-i get nodes --as=jane --as-group=devs
k auth can-i --list -n dev --as=system:serviceaccount:dev:app      # tot ce poate
```
⚠️ La `--as`, SA-ul se scrie complet: `system:serviceaccount:<ns>:<nume>`. La `--serviceaccount` din binding se scrie `ns:nume`.

## 4. Inspecție
```bash
k get role,rolebinding -n dev -o wide     # wide arată rolul, userii, SA-urile
k describe role pod-reader -n dev
k get clusterrolebinding -o wide | grep app
```
Mesajul `Forbidden` îți spune exact ce lipsește:
`User "system:serviceaccount:dev:app" cannot list resource "pods" in API group "" in the namespace "dev"`
→ verb `list`, resource `pods`, apiGroup `""` (core), namespace `dev`.

## 5. YAML (când trebuie editat de mână)
```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { name: pod-reader, namespace: dev }
rules:
- apiGroups: [""]               # "" = core (pods, svc, cm, secrets)
  resources: ["pods", "pods/log"]
  verbs: ["get", "list", "watch"]
- apiGroups: ["apps"]           # deployments, statefulsets, daemonsets, replicasets
  resources: ["deployments"]
  verbs: ["*"]
```
Grupul unei resurse îl afli din coloana APIVERSION: `k api-resources | grep -i deploy`.

## 6. ServiceAccount în pod
```bash
k set serviceaccount deploy/web app -n dev     # sau spec.serviceAccountName în pod template
k create token app -n dev                       # token temporar (pentru test / kubeconfig)
```
`serviceAccountName` nu poate fi schimbat pe un pod existent → îl schimbi în Deployment, sau recreezi pod-ul.

## 7. User nou cu certificat (CSR)
```bash
openssl genrsa -out jane.key 2048
openssl req -new -key jane.key -out jane.csr -subj "/CN=jane/O=devs"   # CN = user, O = group
```
```yaml
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: { name: jane }
spec:
  request: <cat jane.csr | base64 -w0>
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: ["client auth"]
```
```bash
k apply -f csr.yaml
k certificate approve jane
k get csr jane -o jsonpath='{.status.certificate}' | base64 -d > jane.crt

k config set-credentials jane --client-certificate=jane.crt --client-key=jane.key --embed-certs
k config set-context jane --cluster=kubernetes --user=jane
k --context=jane get pods          # test fără să schimbi contextul curent
```

## 8. Capcane
- Role și RoleBinding trebuie să fie în **același namespace**.
- `roleRef` e imutabil: ca să schimbi rolul unui binding, îl ștergi și îl recreezi.
- `pods/log` și `pods/exec` sunt resurse separate, nu sunt incluse în `pods`.
- Pentru resurse non-core trebuie grupul corect (`apps`, `batch`, `networking.k8s.io`...), altfel regula nu se potrivește.
- ClusterRole-uri gata făcute: `view`, `edit`, `admin`, `cluster-admin`. Verifică dacă enunțul cere unul dintre ele.
- Nu rula `k config use-context jane` și apoi uita: întrebările următoare vor eșua cu Forbidden.
