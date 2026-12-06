# RBAC for a reporting bot
> Domain: Cluster Architecture · Weight: 6% · ~7 min

In namespace `finance` (already exists):

1. Create a ServiceAccount `report-bot`.
2. Create a Role `pod-reader` that allows `get`, `list`, `watch` on `pods` and `get` on `pods/log` — nothing else.
3. Bind the Role to `report-bot` with a RoleBinding `report-bot-pod-reader`.
4. `report-bot` must also be able to `list` and `get` **nodes** cluster-wide: create a ClusterRole `node-viewer`
   and a ClusterRoleBinding `report-bot-node-viewer`.
5. The deployment `reporter` in `finance` must run as `report-bot`.

Verify with `kubectl auth can-i ... --as=system:serviceaccount:finance:report-bot`.
