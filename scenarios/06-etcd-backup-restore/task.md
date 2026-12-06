# etcd backup and restore
> Domain: Cluster Architecture · Weight: 8% · ~12 min

Work on node `cka-control-plane` (`cka ssh cka-control-plane`). etcd listens on `https://127.0.0.1:2379`.
Certificates are in `/etc/kubernetes/pki/etcd/` (CA `ca.crt`, client cert `server.crt`, key `server.key`).

1. Create a snapshot of the **current** etcd database and save it to `/opt/cka/etcd-backup.db`.
2. An older snapshot exists at `/opt/cka/legacy.db`. Restore it into the data directory
   `/var/lib/etcd-restore` and reconfigure the existing etcd so that the cluster runs from the restored data.
   After the restore, namespace `legacy-app` (which was deleted) must exist again.
