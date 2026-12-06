# Custom Resource Definitions
> Domain: Cluster Architecture · Weight: 5% · ~7 min

1. Install the CRD defined in `~/devbox/cka/work/10-crd/backup-crd.yaml`.
2. In namespace `ops` (create it), create a `Backup` resource named `nightly` with
   schedule `0 2 * * *`, retention of `7` days and target `data-pvc`.
   Use `kubectl explain` to discover the field names.
3. Write the names of **all** CRDs of the API group `gateway.networking.k8s.io` installed in the cluster
   to `~/devbox/cka/work/10-crd/gateway-crds.txt`, one per line.
