# Helm: install, upgrade and rollback
> Domain: Cluster Architecture · Weight: 6% · ~8 min

A Helm chart is available at `~/devbox/cka/work/08-helm/webapp`.

1. Install it as release `webapp` in namespace `web` (create the namespace with Helm) with:
   3 replicas, service type `NodePort` and node port `30080`. Inspect the chart's `values.yaml` for the keys.
2. Upgrade the release `webapp` to use image tag `1.27-alpine`, keeping the values from step 1.
3. The release `old-api` in namespace `legacy` was upgraded recently and its pods no longer start.
   Roll it back to the last working revision.
