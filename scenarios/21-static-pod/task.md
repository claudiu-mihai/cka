# Static pod on a worker
> Domain: Workloads & Scheduling · Weight: 4% · ~5 min

1. Create a **static pod** named `static-web` on node `cka-worker2`, in namespace `default`, running image `nginx:1.27-alpine`,
   with label `tier=static` and container port `80`.
2. Find out which node runs the static pod `kube-scheduler` and the full path of its manifest; write the node name to
   `~/devbox/cka/work/21-static-pod/scheduler-node.txt` and the path to
   `~/devbox/cka/work/21-static-pod/scheduler-manifest.txt`.

Access the node with: `cka ssh cka-worker2`
