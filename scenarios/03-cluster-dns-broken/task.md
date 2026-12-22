# Cluster DNS is broken
> Domain: Troubleshooting · Weight: 7% · ~8 min

Applications report that they cannot resolve service names. From a pod in namespace `dns-test`,
`nslookup web.dns-test.svc.cluster.local` fails.

1. Find and fix the problem(s) with cluster DNS so that service names resolve again.
2. Cluster DNS must run with **2 ready replicas**.
3. Write the ClusterIP of the `kube-dns` service to `~/devbox/cka/work/03-cluster-dns-broken/dns-ip.txt`.
