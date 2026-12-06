# Worker node cka-worker is NotReady
> Domain: Troubleshooting · Weight: 8% · ~12 min

After a maintenance window, node `cka-worker` reports `NotReady`. The node itself is up and reachable.

1. Fix the node so that it becomes `Ready` again and the fix survives a reboot (kubelet must be enabled).
2. Fix the existing configuration on the node. Do not reset or re-join the node.

Access the node with: `cka ssh cka-worker`
