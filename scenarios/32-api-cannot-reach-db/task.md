# api cannot reach db by name
> Domain: Troubleshooting · Weight: 7% · ~10 min

In namespace `finance`, pods with label `app=api` must talk to the Service `db` (port 80).
The security team applied a default-deny policy and an explicit allow policy, yet the `api`
pod reports `wget: bad address 'db'`.

1. Fix the problem so that pods labelled `app=api` can reach `http://db` **by name**.
2. Do not delete or modify the NetworkPolicy `default-deny-all`. Solve it by adding a new NetworkPolicy
   named `allow-dns` that allows only what is needed (DNS on port 53).
3. Pods without the label `app=api` must still be unable to reach `db`.
