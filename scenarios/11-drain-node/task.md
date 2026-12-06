# Node maintenance
> Domain: Cluster Architecture · Weight: 5% · ~6 min

Node `cka-worker` needs a kernel upgrade.

1. Make `cka-worker` unschedulable and evict all workloads from it, so the node can be rebooted safely.
   DaemonSet pods may stay.
2. All replicas of deployment `shop` in namespace `maint` must be running on other nodes afterwards.
   Do not delete or modify the PodDisruptionBudget in `maint`.

Do **not** uncordon the node.
