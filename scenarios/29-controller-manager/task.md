# Deployment creates no pods
> Domain: Troubleshooting · Weight: 7% · ~10 min

In namespace `cm-lab`, the Deployment `api` (3 replicas) was created, but no pods exist for it.
Scheduling works and all nodes are Ready. All control plane pods show `Running`.

1. Find the root cause and fix it, so that `api` has 3 Ready pods.
2. Fix the existing control plane configuration. Do not recreate the Deployment and do not create pods manually.
3. Write the name of the misconfigured component and the faulty flag (one line, e.g. `component --flag=value`) to
   `~/devbox/cka/work/29-controller-manager/cause.txt`.

Access the control plane node with: `cka ssh cka-control-plane`
