# Soluție: logs & top

```bash
k top pods -n monitoring --sort-by=cpu
k top pods -n monitoring --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > ~/devbox/cka/work/12-logs-top/high-cpu.txt

k -n monitoring logs logger                       # eroare: alege un container (app, sidecar)
k -n monitoring logs logger -c app | grep ERROR > ~/devbox/cka/work/12-logs-top/errors.txt
```

**De reținut:**
- `k top` are nevoie de **metrics-server**; fără el: `error: Metrics API not available`.
- `--sort-by=cpu|memory`; `--containers` arată per container; `k top nodes`.
- `k logs`: `-c` container, `--all-containers`, `-p/--previous` (instanța anterioară — esențial la CrashLoopBackOff),
  `-f`, `--since=1h`, `--tail=50`, `-l app=x` (după label).
- Cu API-ul căzut: `/var/log/pods/<ns>_<pod>_<uid>/<container>/0.log` pe nod, sau `crictl logs`.
- La examen verifică fișierul cu `cat` — un header în plus te costă punctele.
