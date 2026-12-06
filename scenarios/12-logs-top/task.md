# Logs and resource usage
> Domain: Troubleshooting · Weight: 5% · ~5 min

Namespace `monitoring` runs several workloads.

1. Find the pod in namespace `monitoring` that uses the **most CPU** and write its name (only the name)
   to `~/devbox/cka/work/12-logs-top/high-cpu.txt`.
2. The pod `logger` has two containers. Write all log lines of container `app` that contain `ERROR`
   to `~/devbox/cka/work/12-logs-top/errors.txt`.

Note: metrics may take ~60 seconds to appear after the scenario starts.
