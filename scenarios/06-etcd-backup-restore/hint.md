Indiciu: flag-urile pentru etcdctl le găsești în `/etc/kubernetes/manifests/etcd.yaml` (`--cert-file`, `--key-file`,
`--trusted-ca-file`). Restore-ul nu are nevoie de certificate (lucrează pe fișier) — în etcd 3.6 se face cu `etcdutl`.
După restore, în manifest schimbi **doar** volumul hostPath, nu și `--data-dir`.
