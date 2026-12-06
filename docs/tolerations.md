# Taints & tolerations — rapid la examen (v1.35)

## 1. Nu există flag imperativ → generezi YAML
`k run` / `k create deploy` nu au opțiune pentru tolerations. Generezi scheletul și adaugi blocul de mână:
```bash
k run nginx --image=nginx $do > pod.yaml
```

## 2. Copiezi taint-ul exact de pe nod
```bash
k describe node node01 | grep -A3 Taints
# Taints: env=prod:NoSchedule
```
Taint-ul are forma `key=value:effect` și se traduce direct în câmpuri:
```yaml
spec:
  tolerations:
  - key: env              # înainte de =
    operator: Equal
    value: prod           # între = și :
    effect: NoSchedule    # după :
  containers:
  - ...
```
**De ce:** scheduler-ul compară toleration-ul cu taint-ul câmp cu câmp. O literă greșită → pod `Pending`.

## 3. Unde pui blocul
| Resursă | Path |
|---|---|
| Pod | `spec.tolerations` (lângă `containers`) |
| Deployment / DaemonSet / StatefulSet / Job | `spec.template.spec.tolerations` |
| CronJob | `spec.jobTemplate.spec.template.spec.tolerations` |

Nu-ți amintești câmpurile? `k explain pod.spec.tolerations`

## 4. Variante cu `Exists`
```yaml
# taint fără valoare (ex: control plane)
- key: node-role.kubernetes.io/control-plane
  operator: Exists
  effect: NoSchedule

# tolerează ORICE taint (cum fac DaemonSet-urile de sistem)
- operator: Exists
```
Cu `Exists` nu pui `value`, altfel validarea respinge obiectul.

## 5. Capcane
- **Toleration ≠ atracție.** Toleration-ul doar *permite* pod-ul pe nodul cu taint. Dacă cerința e „rulează pe node01”,
  ai nevoie și de `nodeSelector` / `nodeAffinity` / `nodeName`.
- `tolerationSeconds` are sens doar cu `effect: NoExecute`: pod-ul mai stă N secunde pe nod, apoi e evacuat.
- `effect` omis → toleration-ul acoperă toate efectele pentru acel key.
- Efecte: `NoSchedule` (pod-urile noi nu intră), `PreferNoSchedule` (evită dacă poate), `NoExecute` (le scoate și pe cele existente).

## 6. Comenzi taint
```bash
k taint node node01 env=prod:NoSchedule      # adaugă
k taint node node01 env=prod:NoSchedule-     # șterge (minus la final)
k taint node node01 env-                     # șterge toate taint-urile cu key-ul env
```

## 7. Docs ca plasă de siguranță
kubernetes.io → caută „taint and toleration” → copiezi exemplul. În vim, `:set paste` înainte de lipire ca să nu se strice indentarea.

## 8. Verificare
```bash
k get pod nginx -o wide                    # pe ce nod a ajuns
k describe pod nginx | grep -A5 Events     # Pending → mesajul spune ce taint nu e tolerat
```
