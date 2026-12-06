# Soluție: native sidecar

```bash
k -n sidecar edit deploy web-logs
```
```yaml
    spec:
      initContainers:
        - name: log-shipper
          image: busybox:1.37
          restartPolicy: Always            # ← asta îl face sidecar
          command: [sh, -c, tail -F /var/log/app/app.log]
          volumeMounts:
            - { name: logs, mountPath: /var/log/app }
      containers:
        - name: app
          ...
```
```bash
k -n sidecar rollout status deploy web-logs
k -n sidecar get pods                      # READY 2/2
k -n sidecar logs deploy/web-logs -c log-shipper -f
```

**De ce native sidecar și nu un al doilea container în `containers`?**
- Pornește **înaintea** containerelor principale (ca init) și rămâne pornit; e oprit **după** ele.
- La Jobs, nu ține podul în viață după ce containerul principal termină (problema clasică a sidecar-elor vechi).
- Suportă probes (startup/readiness/liveness), spre deosebire de init containers obișnuite.

**Capcană:** `tail -F` (mare) reîncearcă dacă fișierul nu există încă; `-f` (mic) ar ieși cu eroare dacă
sidecar-ul pornește înainte ca aplicația să creeze fișierul.
