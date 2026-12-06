# Soluție: drain

```bash
k get pods -A -o wide --field-selector spec.nodeName=cka-worker
k drain cka-worker
#  error: cannot delete DaemonSet-managed Pods (use --ignore-daemonsets)
#         cannot delete Pods with local storage (use --delete-emptydir-data)
#         cannot delete Pods that declare no controller (use --force)
k drain cka-worker --ignore-daemonsets --delete-emptydir-data --force
#  evicting pod maint/shop-...   (unul câte unul, PDB minAvailable=3 din 4)
k get nodes                      # cka-worker Ready,SchedulingDisabled
k -n maint get pods -o wide
```

**De ce:** `drain` = `cordon` (unschedulable) + **eviction** pentru fiecare pod. Eviction API respectă PDB-urile:
dacă evacuarea ar coborî sub `minAvailable`, așteaptă (retry) până se ridică alt pod în altă parte.

**Flag-urile, pe înțeles:**
- `--ignore-daemonsets` — podurile DS nu pot fi mutate (controllerul le-ar recrea imediat pe același nod).
- `--delete-emptydir-data` — datele din emptyDir se pierd; trebuie să confirmi explicit.
- `--force` — poduri fără controller (ca `debug-tool`) **nu vor fi recreate** nicăieri.
- După mentenanță: `k uncordon cka-worker`. Podurile existente **nu** se mută înapoi singure.

**Capcană:** `k cordon` singur nu mută nimic — doar oprește scheduling-ul de poduri noi.
