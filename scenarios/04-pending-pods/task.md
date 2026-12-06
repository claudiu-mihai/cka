# Pods stuck in Pending
> Domain: Troubleshooting · Weight: 6% · ~7 min

In namespace `shop`, the deployment `api` should run 3 replicas, but its pods stay `Pending`.

1. Make all 3 replicas `Running`.
2. Do **not** remove or change the `nodeSelector` of the deployment — the pods must run on nodes
   that have SSD disks. Node `cka-worker` has an SSD.
3. Do not remove any taints from nodes.
