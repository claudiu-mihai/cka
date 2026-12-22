# Fix the broken workloads in storefront
> Domain: Troubleshooting · Weight: 7% · ~12 min

The namespace `storefront` contains four Deployments: `catalog`, `cart`, `checkout` and `payments`.
None of them has all replicas available.

1. Find the root cause for each Deployment and fix it so that **all replicas are Ready**.
2. Do not delete any Deployment, do not remove probes, and do not change the ConfigMap `cart-config`.
3. Write the root cause of each Deployment, one per line, in the format `<deployment>: <cause>`, to
   `~/devbox/cka/work/27-broken-workloads/causes.txt`.
