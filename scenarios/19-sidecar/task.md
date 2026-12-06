# Add a native sidecar container
> Domain: Workloads & Scheduling · Weight: 5% · ~7 min

In namespace `sidecar`, the deployment `web-logs` writes its logs to `/var/log/app/app.log` inside a shared
`emptyDir` volume named `logs`.

1. Add a **native sidecar container** (an init container that keeps running for the pod's lifetime)
   named `log-shipper`, image `busybox:1.37`, command `tail -F /var/log/app/app.log`.
2. It must mount the existing `logs` volume at `/var/log/app`.
3. The deployment must end up with all pods `2/2` ready, and `kubectl logs ... -c log-shipper` must show the app's log lines.

Do not change the existing `app` container.
