# New pods are stuck in Pending
> Domain: Troubleshooting · Weight: 7% · ~10 min

The Deployment `web` in namespace `pending-app` was created a few minutes ago, but none of its pods has
been assigned to a node. The nodes are healthy and have plenty of free capacity.

1. Find out which cluster component is responsible and fix it, so that all pods of `web` are Running.
2. Fix the existing configuration. Do not recreate the cluster and do not schedule the pods manually
   (no `nodeName`).

Access the control plane node with: `cka ssh cka-control-plane`
