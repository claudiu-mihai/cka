# Soluție: rollout

```bash
k -n release get pods                          # ImagePullBackOff
k -n release rollout history deploy checkout
k -n release rollout undo deploy checkout      # (sau --to-revision=1)
k -n release rollout status deploy checkout

k -n release patch deploy checkout -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
#   sau k edit
k -n release scale deploy checkout --replicas 4
k -n release set image deploy/checkout nginx=nginx:1.27-alpine
k -n release rollout status deploy checkout
```

**De reținut:**
- Numele containerului în `set image` (`nginx=...`) — îl afli cu `k get deploy -o yaml` sau `describe`.
  `k create deploy` numește containerul după imagine.
- `maxSurge`/`maxUnavailable` acceptă număr sau procent (implicit 25%/25%).
- `rollout undo` fără `--to-revision` = revizia anterioară. Undo creează o revizie nouă (numărul crește).
- `rollout pause` / `resume` — grupezi mai multe modificări într-un singur rollout.
- `kubectl annotate deploy X kubernetes.io/change-cause="..."` → apare în `rollout history` (`--record` e deprecated).
- Strategia `Recreate` = oprește tot, apoi pornește noile poduri (downtime).
