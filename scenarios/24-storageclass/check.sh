#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq "fast: provisioner/reclaim/binding/expansion" \
   "$(jp sc fast '{.provisioner}/{.reclaimPolicy}/{.volumeBindingMode}/{.allowVolumeExpansion}')" \
   "rancher.io/local-path/Delete/WaitForFirstConsumer/true"
defaults=$(kubectl get sc -o json | jq -r '[.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true") | .metadata.name] | join(",")')
eq "singura SC default este fast" "$defaults" "fast"
eq "PVC cache: storageClassName (atribuit automat) fast" "$(jp -n apps pvc cache '{.spec.storageClassName}')" "fast"
eq "PVC cache Bound, 200Mi" "$(jp -n apps pvc cache '{.status.phase}/{.spec.resources.requests.storage}')" "Bound/200Mi"
eq "pod cache-user rulează cu PVC cache" "$(jp -n apps pod cache-user '{.status.phase}/{.spec.volumes[*].persistentVolumeClaim.claimName}')" "Running/cache"
eq "provisioner.txt" "$(tr -d ' \n' <"$LAB_DIR/work/24-storageclass/provisioner.txt" 2>/dev/null)" "$(jp sc standard '{.provisioner}')"
summary
