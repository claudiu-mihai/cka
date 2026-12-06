# Network policies
> Domain: Services & Networking · Weight: 7% · ~10 min

Namespace `netpol-app` runs pods `frontend` (label `app=frontend`), `backend` (`app=backend`, port 80)
and `db` (`app=db`, port 80).

1. Create a NetworkPolicy `default-deny-ingress` that denies **all ingress** traffic to all pods in `netpol-app`.
2. Create a NetworkPolicy `backend-allow` so that pods with `app=backend` accept traffic on **TCP 80** only from:
   - pods with `app=frontend` in the same namespace, and
   - any pod in namespaces labeled `team=monitoring`.
3. Create a NetworkPolicy `db-allow` so that `db` accepts traffic on TCP 80 only from `backend`.

Namespace `observe` is already labeled `team=monitoring`. Do not modify existing pods or namespaces.
