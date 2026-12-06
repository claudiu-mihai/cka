# Soluție: PriorityClass + affinity

```bash
k create priorityclass critical-batch --value=1000000 --description="batch critic"
k label node cka-worker cka-worker2 zone=eu-west-1
k get pc system-node-critical -o jsonpath='{.value}' > ~/devbox/cka/work/20-priority-affinity/snc.txt
k -n sched create deploy batch --image=nginx:1.27-alpine --replicas=2 $do > batch.yaml
vim batch.yaml
```
```yaml
    spec:
      priorityClassName: critical-batch
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
              - matchExpressions:
                  - { key: zone, operator: In, values: [eu-west-1] }
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels: { app: batch }
              topologyKey: kubernetes.io/hostname
      containers: ...
```
```bash
k apply -f batch.yaml
k -n sched get pods -o wide
```

**De reținut:**
- **PriorityClass**: valoare mai mare = mai important. Dacă nu încape, scheduler-ul poate **preempta** (evacua)
  poduri cu prioritate mai mică. `preemptionPolicy: Never` dezactivează asta. `system-*` sunt rezervate.
- `required...` = filtru strict (Pending dacă nu se poate); `preferred...` = scor (cu `weight`).
- `nodeSelector` = formă simplă de nodeAffinity (doar egalitate).
- Anti-affinity `required` + 3 replici + 2 workeri → al 3-lea pod rămâne Pending (control-plane are taint).
- **Capcană:** dacă adaugi anti-affinity `required` pe un deployment **existent**, rolling update-ul se blochează:
  podul nou nu are voie lângă podurile vechi (același label `app=batch`), care ocupă deja ambii workeri.
  Soluție: `k scale --replicas 0` apoi înapoi la 2, sau strategia `Recreate`. Creat de la zero cu affinity — nicio problemă.
- `topologySpreadConstraints` = alternativa modernă pentru distribuție echilibrată (maxSkew).
