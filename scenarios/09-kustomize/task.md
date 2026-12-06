# Kustomize overlay for production
> Domain: Cluster Architecture · Weight: 5% · ~8 min

A Kustomize base exists in `~/devbox/cka/work/09-kustomize/base`. Do **not** modify the base.

Create an overlay in `~/devbox/cka/work/09-kustomize/overlays/prod` that:

1. deploys everything into namespace `kprod` (create the namespace),
2. prefixes all resource names with `prod-`,
3. adds the label `env: prod` to all resources **and** to the pod selector/template,
4. sets the deployment replicas to `3`,
5. changes the generated ConfigMap so that `LOG_LEVEL=warn`.

Apply the overlay to the cluster.
