# ConfigMaps and Secrets
> Domain: Workloads & Scheduling · Weight: 5% · ~8 min

In namespace `config` (already exists):

1. Create a ConfigMap `app-settings` with `MODE=production` and `PORT=8080`.
2. Create a Secret `db-creds` (type Opaque) with `username=admin` and `password=S3cr3t!pass`.
3. Create a pod `app` (image `busybox:1.37`, command `sleep 3600`) that:
   - loads **all** keys of `app-settings` as environment variables,
   - has an environment variable `DB_USER` taken from key `username` of `db-creds`,
   - mounts the Secret `db-creds` read-only at `/etc/db`.
4. The Secret `legacy-token` in `config` already exists. Write its **decoded** `token` value to
   `~/devbox/cka/work/18-configmap-secret/token.txt`.
