# CKA Lab – plan de implementare

**Goal:** laborator CKA local: cluster kind v1.35 + CLI `./cka` cu scenarii (setup/check/hint/solution) + mock exam; VM-uri lima pentru kubeadm.
**Architecture:** bash peste kubectl; kubeconfig izolat `cka/.kube/config`; mașină podman dedicată `cka` (rootful, 4 CPU, 6 GB).
**Spec:** docs/design.md

## Constrângeri globale
- Kubernetes v1.35 (kindest/node:v1.35.8); VM-uri: kubeadm v1.34 → upgrade la v1.35.
- Toate comenzile kubectl/helm din laborator folosesc `KUBECONFIG=$HOME/devbox/cka/.kube/config`.
- `check.sh` = strict read-only, exit 0 doar dacă toate criteriile trec.
- Enunțurile în engleză (ca la examen), explicațiile din solution.md în română.

## Review focus
1. `check` rulat înainte de `start` → mesaj clar, nu stack trace.
2. `start` rulat de două ori → idempotent (reset + setup).
3. Scenariile de troubleshooting care strică nodul trebuie să aibă `reset` care repară nodul.
4. Mock exam: scor parțial pe criterii, nu doar pe sarcină.
5. Clusterul oprit / podman oprit → `./cka` spune ce să pornești.

## Tasks
1. **Guard + CLAUDE.md:** excepție în guard.py (cwd sub ~/devbox/cka ȘI kubeconfig de laborator explicit); test cu payload-uri JSON (lab → permis; fără kubeconfig → deny; altă locație → deny).
2. **Cluster:** `cluster/kind.yaml`, `cluster/up.sh` (kind create + Calico + metrics-server + Gateway API CRDs + local-path default SC), `cluster/down.sh`, `env.sh`. Verificare: 3 noduri Ready, `kubectl top nodes` merge.
3. **CLI `./cka`:** list/start/check/hint/solution/reset/ssh/exam + `lib/check.sh` (helpers `pass`/`fail`/`summary`). Test: un scenariu demo trece/pică corect.
4. **Scenarii lot 1 (troubleshooting + arhitectură):** kubelet worker, static pod apiserver, CoreDNS, pod pending, service fără endpoints, etcd backup/restore, RBAC, Helm, Kustomize, CRD, drain. Fiecare: start → check FAIL; aplic soluția → check PASS; reset.
5. **Scenarii lot 2 (networking, workloads, storage):** NetworkPolicy, NodePort, Ingress, Gateway/HTTPRoute, DNS, rollout/rollback, HPA, ConfigMap/Secret, sidecar, taints/affinity, PriorityClass, PV/PVC, SC default, PVC resize.
6. **Mock exam** + `docs/tips.md`.
7. **VM lima:** `vm/up.sh` (2 VM Ubuntu, containerd, kubeadm/kubelet v1.34), scenarii kubeadm init/join/upgrade.
8. **Scenarii lot 3 (troubleshooting, 27–32):** workload-uri stricate (image/config/probe/command), scheduler căzut,
   controller-manager cu controller dezactivat, kube-proxy cu config greșit, kubelet (ExecStart + kubelet.conf),
   NetworkPolicy care blochează DNS. În mock exam, 02/28/29/30 sunt în grupul `controlplane` (max. unul, pregătit ultimul).
