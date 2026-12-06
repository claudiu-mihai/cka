# ResourceQuota and LimitRange
> Domain: Workloads & Scheduling · Weight: 4% · ~7 min

In namespace `team-a` (exists):

1. Create a LimitRange `defaults` so that containers without resources get **requests** `cpu=100m, memory=64Mi`
   and **limits** `cpu=200m, memory=128Mi`.
2. Create a ResourceQuota `team-a-quota` limiting the namespace to: `pods=5`, `requests.cpu=1`, `limits.memory=1Gi`.
3. The deployment `worker` in `team-a` should run 3 replicas but has 0 pods. Find out why and fix it
   **without** changing the quota or LimitRange you created and without adding resources to the deployment manually.
