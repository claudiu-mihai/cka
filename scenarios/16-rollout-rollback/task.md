# Rolling update and rollback
> Domain: Workloads & Scheduling · Weight: 5% · ~6 min

In namespace `release`, the deployment `checkout` was just updated and its new pods fail to start.

1. Roll `checkout` back to the previous working revision.
2. Configure its update strategy so that during updates there is **never** less than the desired number of
   ready pods, and at most **1** extra pod is created.
3. Scale it to `4` replicas.
4. Then update the container image to `nginx:1.27-alpine` and make sure the rollout completes.
