# Laborator CKA local – design

## Intenție
Pregătire intensivă pentru examenul CKA (examen: săptămâna 7–11 dec 2026). Scenarii ca la examen,
rezolvate doar din terminal, cu verificare automată și explicații. Timp scurt → prioritate pe
domeniile cu pondere mare și pe un mock exam cronometrat.

## Obiective / Non-obiective
- DA: scenarii pe toate domeniile curriculumului curent (inclusiv noutățile 2025: Helm, Kustomize,
  Gateway API, CRD/operatori, HPA, PriorityClass, sidecar containers nativi).
- DA: verificare automată (read-only) + soluție explicată pentru fiecare scenariu.
- DA: mock exam: ~16 sarcini aleatoare, cronometru 2h, scor la final.
- NU: UI web, simulare killer.sh cu noduri multiple prin ssh peste tot.
- Anti-obiectiv: scenarii care „trec” la verificare fără să fi exersat comenzile reale.

## Constrângeri
- Mac arm64, 16 GB RAM, Docker + kind + kubectl deja instalate.
- Hook-ul infra-guard blochează `kubectl apply/create/delete` pentru Claude → scripturile de
  setup/reset le rulează utilizatorul. Claude poate rula doar verificări read-only.
- Versiunea Kubernetes = cea curentă a examenului (verificată la implementare).

## Abordare aleasă: hibrid
- **kind** (1 control-plane + 2 workeri) pentru ~90% din scenarii. Acces pe nod: `docker exec -it <nod> bash`.
- **lima** (2 VM Ubuntu, kubeadm) doar pentru: `kubeadm init/join`, upgrade control-plane + worker,
  instalare CNI de la zero. VM-urile pornesc cu versiunea N-1, ca să poți face upgrade la N.
- Alternative respinse: doar kind (upgrade/join nerealist), doar VM-uri (prea lent pentru reset-uri dese).

## Structură
```
cka/
  cka                       # CLI: list | start <id> | check <id> | hint <id> | solution <id> | reset <id> | exam
  cluster/kind.yaml up.sh down.sh   # cluster kind + metrics-server + CNI cu NetworkPolicy + Gateway API CRDs
  vm/up.sh down.sh                  # lima: cp + worker, pregătite pentru kubeadm (containerd, pachete N-1)
  scenarios/<NN-nume>/
    task.md     # enunț în stil examen (în engleză, ca la examen), cu pondere și context
    setup.sh    # creează starea inițială (inclusiv lucruri stricate)
    check.sh    # verificări read-only, PASS/FAIL per criteriu
    solution.md # soluția pas cu pas + de ce + capcane
  docs/tips.md   # alias-uri, vim, kubectl explain, imperative + --dry-run=client -o yaml, docs permise
```

## Scenarii (ordinea = prioritate)
Troubleshooting (30%): kubelet oprit/configurat greșit pe worker; static pod apiserver stricat;
CoreDNS căzut; pod CrashLoop/ImagePull/Pending (taint, resurse, nodeSelector); service fără endpoints
(selector greșit); logs/events în fișier.
Cluster architecture (25%): etcd backup + restore; RBAC (Role/ClusterRole/SA, `auth can-i`);
Helm install/upgrade cu values; Kustomize overlay; CRD + custom resource; drain/cordon;
[VM] kubeadm upgrade cp+worker; [VM] kubeadm join cu token nou.
Services & networking (20%): NetworkPolicy (ingress/egress, namespaceSelector); Service
ClusterIP/NodePort; Ingress; Gateway + HTTPRoute; DNS lookup din pod.
Workloads & scheduling (15%): rolling update + rollback; HPA; ConfigMap/Secret montate;
sidecar container nativ; affinity/taints/tolerations; PriorityClass; resource requests/limits.
Storage (10%): PV + PVC + pod; StorageClass default; PVC resize; accessModes/reclaimPolicy.

## Lăsat la implementare
Versiunile exacte (kind node image, Calico vs kindnet pentru NetworkPolicy, controller Gateway API),
formatul exact al output-ului din check.sh.
