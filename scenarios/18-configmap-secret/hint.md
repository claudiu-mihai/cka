Indiciu: `k create cm ... --from-literal`, `k create secret generic ... --from-literal` (pune `'S3cr3t!pass'` între
ghilimele simple — `!` e special în shell). Pod: `k run app --image=busybox:1.37 $do -- sleep 3600 > pod.yaml`, apoi
adaugi `envFrom`, `env.valueFrom.secretKeyRef`, `volumes.secret`. Decodare: `base64 -d`.
