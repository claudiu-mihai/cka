# Bring the API server back
> Domain: Troubleshooting · Weight: 8% · ~10 min

A colleague changed the configuration of the control plane on `cka-control-plane` and now
`kubectl` cannot reach the cluster.

1. Restore the cluster so that `kubectl get nodes` works again.
2. Do **not** recreate the cluster and do not restore any backup — fix the existing configuration.

Access the node with: `cka ssh cka-control-plane`
