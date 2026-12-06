# PriorityClass and pod (anti-)affinity
> Domain: Workloads & Scheduling · Weight: 6% · ~10 min

1. Create a PriorityClass `critical-batch` with value `1000000`. It must **not** be the global default.
2. In namespace `sched` (exists), create a deployment `batch` (image `nginx:1.27-alpine`, 2 replicas) that:
   - uses PriorityClass `critical-batch`,
   - only runs on nodes labeled `zone=eu-west-1` (required, use node affinity),
   - never runs two replicas on the same node (required pod anti-affinity on `kubernetes.io/hostname`).
3. Label both worker nodes with `zone=eu-west-1`.
4. Write the `value` of the existing PriorityClass `system-node-critical` to
   `~/devbox/cka/work/20-priority-affinity/snc.txt`.
