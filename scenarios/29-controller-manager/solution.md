# Soluție: controller-manager cu replicaset-controller dezactivat

```bash
k -n cm-lab get deploy,rs,pods
# deployment.apps/api   0/3
# replicaset.apps/api-… DESIRED 3  CURRENT 0     ← RS există, dar nu creează poduri
k -n cm-lab describe rs | tail -3      # Events: <none>  → controllerul RS nu rulează

# deployment-controller a mers (a creat RS-ul); replicaset-controller nu.
# Ambele rulează în kube-controller-manager:
k -n kube-system get pod kube-controller-manager-cka-control-plane -o yaml | grep -- --controllers
#   --controllers=*,bootstrapsigner,tokencleaner,-replicaset-controller
#   „-nume” DEZACTIVEAZĂ un controller

cka ssh cka-control-plane
vim /etc/kubernetes/manifests/kube-controller-manager.yaml
#   --controllers=*,bootstrapsigner,tokencleaner
# kubelet repornește static pod-ul; după ~30s RS-ul creează podurile
k -n cm-lab get pods

echo 'kube-controller-manager --controllers=*,bootstrapsigner,tokencleaner,-replicaset-controller' \
  > ~/devbox/cka/work/29-controller-manager/cause.txt
```

**De ce:** fiecare verigă din lanț are controllerul ei, iar toate rulează în kube-controller-manager:
- deployment-controller creează și scalează ReplicaSet-uri;
- replicaset-controller creează poduri;
- endpointslice-controller populează EndpointSlices;
- node-lifecycle-controller marchează nodurile NotReady și evacuează podurile;
- namespace-controller șterge conținutul namespace-urilor în Terminating.

Lecția de troubleshooting: **un pod Running nu înseamnă o componentă sănătoasă**. Când lanțul se rupe fără
evenimente, citește flagurile componentei responsabile și logurile ei:
`kubectl -n kube-system logs kube-controller-manager-cka-control-plane | grep -i replicaset`.

**Alte defecte frecvente la controller-manager:**
- `--kubeconfig` greșit (podul intră în CrashLoop);
- `--cluster-signing-cert-file` greșit (CSR-urile nu se mai semnează, deci nodurile noi nu pot face join);
- `--service-account-private-key-file` greșit (token-urile pentru SA nu mai merg).
