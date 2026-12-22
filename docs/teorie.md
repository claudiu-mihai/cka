# CKA — teoria pe tot curriculumul (v1.35)

Concepte + *de ce* funcționează așa. Comenzile detaliate sunt în documentele dedicate:
[tips.md](tips.md) · [etcd.md](etcd.md) · [rbac.md](rbac.md) · [tolerations.md](tolerations.md)

| Domeniu | Pondere |
|---|---|
| Troubleshooting | **30%** |
| Cluster Architecture, Installation & Configuration | **25%** |
| Services & Networking | **20%** |
| Workloads & Scheduling | **15%** |
| Storage | **10%** |

**Formatul examenului:** 2 ore, ~15–20 sarcini practice, prag de trecere 66%. Lucrezi într-un desktop remote, cu un singur
tab de browser pentru documentația permisă. Fiecare sarcină are context sau nod propriu.

---

## 1. Arhitectura clusterului

### Schema
```mermaid
flowchart TB
    kubectl["kubectl<br/>~/.kube/config = admin.conf"]

    subgraph CP["Control plane node"]
        subgraph SP["static pods: /etc/kubernetes/manifests/"]
            sched["kube-scheduler<br/>:10259"]
            api["kube-apiserver :6443<br/>authn → authz (RBAC) → admission"]
            cm["kube-controller-manager<br/>:10257"]
            etcd[("etcd :2379<br/>/var/lib/etcd")]
        end
        kubeletCP["kubelet (systemd)"]
        crCP["containerd"]
    end

    subgraph W["Worker node (× N)"]
        kubelet["kubelet (systemd) :10250<br/>/var/lib/kubelet/config.yaml<br/>/etc/kubernetes/kubelet.conf"]
        cr["containerd"]
        podA["Pod A<br/>10.244.1.5"]
        podB["Pod B<br/>10.244.1.6"]
        cni["CNI (Calico)<br/>rețeaua pod-urilor"]
        proxy["kube-proxy (DaemonSet)<br/>iptables / nftables"]
    end

    kubectl -->|"HTTPS :6443"| api
    api <-->|"singurul client etcd"| etcd
    sched -->|"watch · scrie nodeName"| api
    cm -->|"watch · reconciliere"| api
    kubeletCP -->|CRI| crCP
    crCP -.->|"rulează static pod-urile"| api

    kubelet -->|"watch pod-uri · status"| api
    api -.->|"logs / exec :10250"| kubelet
    kubelet -->|CRI| cr
    cr --> podA
    cr --> podB
    cni --- podA
    cni --- podB
    proxy -->|"watch Services · EndpointSlices"| api
    proxy -.->|"ClusterIP / NodePort → IP pod"| podA
```

<details>
<summary>Varianta text (pentru terminal / fără Mermaid)</summary>

```
                             kubectl  (~/.kube/config = admin.conf)
                                                │ HTTPS :6443
┌─── CONTROL PLANE NODE ────────────────────────┼────────────────────────────┐
│                                               ▼                            │
│ ┌──────────────────────┐         ┌──────────────────────────────┐          │
│ │    kube-scheduler    │◄───────►│        kube-apiserver        │          │
│ │        :10259        │  watch  │            :6443             │          │
│ └──────────────────────┘         │                              │          │
│ ┌──────────────────────┐         │  authn → authz (RBAC) →      │          │
│ │kube-controller-mgr   │◄───────►│  admission → scrie în etcd   │          │
│ │        :10257        │  watch  └───────────────┬──────────────┘          │
│ └──────────────────────┘                         │ TLS :2379               │
│                                  ┌───────────────▼──────────────┐          │
│                                  │             etcd             │          │
│                                  │   date: /var/lib/etcd        │          │
│                                  └──────────────────────────────┘          │
│ kubelet (systemd) ─CRI─► containerd        kube-proxy · CNI                │
│ static pods: /etc/kubernetes/manifests/ (pornite direct de kubelet)        │
└─────────────────────────────────────────────────┬──────────────────────────┘
                                                  │ :6443  kubelet face watch
                                                  │ pe pod-urile nodului său
                                                  │ și raportează status
┌──────────────────────── WORKER NODE (× N) ──────┼──────────────────────────┐
│                                                 ▼                          │
│ kubelet (systemd) :10250                                                   │
│   config:     /var/lib/kubelet/config.yaml                                 │
│   kubeconfig: /etc/kubernetes/kubelet.conf                                 │
│       │ CRI (unix socket)                                                  │
│       ▼                                                                    │
│ containerd ──► ┌─────────────┐  ┌─────────────┐                            │
│                │    Pod A    │  │    Pod B    │   IP-uri din pod CIDR      │
│                │  10.244.1.5 │  │  10.244.1.6 │   (fiecare pod are IP      │
│                └──────┬──────┘  └──────┬──────┘    propriu, fără NAT)      │
│ CNI (Calico) ─────────┴────────────────┴── rețeaua pod-urilor              │
│ kube-proxy (DaemonSet) → reguli iptables/nftables:                         │
│                          ClusterIP / NodePort → IP-urile pod-urilor        │
└────────────────────────────────────────────────────────────────────────────┘
```

</details>

**Cine cu cine vorbește:**
- **Doar apiserver-ul vorbește cu etcd.** Toate celelalte componente (scheduler, controller-manager, kubelet,
  kube-proxy, kubectl) vorbesc **doar cu apiserver-ul**.
- Scheduler-ul și controller-manager-ul nu „trimit comenzi” nodurilor: fac *watch* pe apiserver și scriu modificări
  (ex. `nodeName`). Kubelet vede modificarea prin propriul watch și acționează.
- Excepție de direcție: la `k logs` / `k exec`, apiserver-ul se conectează la kubelet pe `:10250`.
- Și control plane-ul are kubelet + containerd: fără ele, static pod-urile nu ar porni.

### Control plane
| Componentă | Rol | Dacă pică |
|---|---|---|
| **kube-apiserver** | singurul punct de intrare; autentificare → autorizare (RBAC) → admission → scrie în etcd | `kubectl` nu răspunde deloc |
| **etcd** | baza de date key-value cu toată starea clusterului | apiserver-ul nu pornește / nu răspunde |
| **kube-scheduler** | alege nodul pentru pod-urile cu `nodeName` gol | pod-uri `Pending`, NODE `<none>`, **fără evenimente** |
| **kube-controller-manager** | buclele de reconciliere (Deployment→RS→Pod, noduri, SA, endpoints...) | Deployment fără RS / RS fără pod-uri, fără evenimente |

### Pe fiecare nod
| Componentă | Rol |
|---|---|
| **kubelet** | serviciu systemd (nu pod!). Primește pod-urile de la apiserver și le pornește prin CRI. Rulează și static pod-urile. |
| **container runtime** (containerd) | pornește containerele efectiv. Debug cu `crictl`. |
| **kube-proxy** | DaemonSet. Traduce Services în reguli iptables/nftables/ipvs pe nod. |
| **CNI plugin** (Calico, Cilium, Flannel) | dă IP-uri pod-urilor și le leagă în rețea. Fără CNI, nodul e `NotReady`. |

### Static pods
Fișiere YAML în `/etc/kubernetes/manifests/`, citite direct de kubelet, fără apiserver. Așa pornește control plane-ul
în kubeadm: apiserver-ul nu se poate porni pe sine. În `kubectl` apar ca **mirror pods** (`<nume>-<nod>`) și nu pot fi
șterse de acolo. Le modifici editând fișierul, iar kubelet le recreează singur.

### Ce se întâmplă la `k create deploy web --image=nginx`
1. apiserver: autentificare, RBAC, admission → salvează Deployment-ul în etcd
2. controller-manager (deployment controller) → creează ReplicaSet-ul
3. controller-manager (replicaset controller) → creează Pod-urile, cu `nodeName` gol
4. scheduler → alege nodul și scrie `nodeName`
5. kubelet de pe acel nod → CRI pornește containerele, CNI dă IP-ul pod-ului

```mermaid
sequenceDiagram
    autonumber
    participant U as kubectl
    participant A as kube-apiserver
    participant E as etcd
    participant CM as controller-manager
    participant S as scheduler
    participant K as kubelet (node01)
    participant R as containerd + CNI
    U->>A: create Deployment
    A->>A: authn → RBAC → admission
    A->>E: salvează Deployment
    CM-->>A: watch: Deployment nou
    CM->>A: creează ReplicaSet
    CM->>A: creează Pod-uri (nodeName gol)
    S-->>A: watch: Pod fără nod
    S->>A: scrie nodeName = node01
    K-->>A: watch: Pod nou pe node01
    K->>R: CRI: pornește containerele · CNI: IP pod
    K->>A: status: Running
    Note over A,E: orice scriere (pașii 5, 6, 8, 11) ajunge în etcd tot prin apiserver
```

Știind lanțul, la troubleshooting localizezi componenta căzută după **unde s-a oprit** lanțul.

---

## 2. Cluster Architecture, Installation & Configuration (25%)

### RBAC
Detaliat în [rbac.md](rbac.md). Pe scurt: Role/ClusterRole = *ce*, Binding = *cine* și *unde*. Testezi cu `k auth can-i ... --as`.

### kubeadm — instalare
Pregătirea fiecărui nod: swap oprit, module `overlay` și `br_netfilter`, sysctl `net.ipv4.ip_forward=1`, containerd cu
`SystemdCgroup = true`, pachetele `kubeadm`, `kubelet`, `kubectl` (cu `apt-mark hold`).
```bash
kubeadm init --pod-network-cidr=192.168.0.0/16 --apiserver-advertise-address=<ip>
# → copiezi admin.conf în ~/.kube/config, instalezi CNI-ul
kubeadm token create --print-join-command     # pe control plane
kubeadm join <ip>:6443 --token ... --discovery-token-ca-cert-hash sha256:...   # pe worker
```
**De ce cgroup driver systemd:** kubelet și containerd trebuie să folosească același driver. Dacă diferă, pod-urile
repornesc în buclă.

### kubeadm — upgrade (o versiune minoră o dată: 1.34 → 1.35)
Ordinea: **kubeadm → control plane → kubelet/kubectl**, întâi pe control plane, apoi pe fiecare worker.
1. Control plane: upgrade la pachetul kubeadm → `kubeadm upgrade plan` → `kubeadm upgrade apply v1.35.x` → drain →
   upgrade la kubelet și kubectl → `systemctl daemon-reload && systemctl restart kubelet` → uncordon
2. Worker: upgrade la kubeadm → `kubeadm upgrade node` → drain (de pe control plane) → kubelet și kubectl → restart → uncordon

**De ce această ordine:** kubelet poate fi cu cel mult 3 versiuni minore în urma apiserver-ului, dar niciodată mai nou.
Apiserver-ul se actualizează primul.

### Certificate
`/etc/kubernetes/pki/`, valabile 1 an (CA-ul 10 ani). `kubeadm certs check-expiration` / `kubeadm certs renew all`. După
renew, static pod-urile trebuie repornite (muți manifestul din folder și îl pui înapoi).

### HA control plane
- **Stacked etcd:** etcd rulează pe aceleași noduri ca restul control plane-ului. Mai simplu, dar un nod pierdut
  înseamnă și un membru etcd pierdut.
- **External etcd:** cluster etcd separat. Mai rezistent, dar ai mai multe mașini de administrat.
- În față ai un load balancer pentru apiserver: `kubeadm init --control-plane-endpoint <lb>:6443 --upload-certs`, apoi
  `kubeadm join ... --control-plane --certificate-key <key>`.
- etcd are nevoie de **quorum** (majoritate): 3 membri suportă căderea unuia, 5 membri suportă căderea a doi. De aceea
  numărul de membri e impar.

### etcd backup/restore
Detaliat în [etcd.md](etcd.md). `etcdctl snapshot save` (cu certificate), `etcdutl snapshot restore` într-un director nou,
apoi schimbi `hostPath` în `etcd.yaml`.

### Mentenanță noduri
- `k cordon` → nodul e marcat `SchedulingDisabled`, pod-urile existente rămân
- `k drain --ignore-daemonsets [--delete-emptydir-data] [--force]` → cordon + evacuează pod-urile
- `k uncordon` → nodul primește din nou pod-uri

Drain-ul respectă **PodDisruptionBudget**. Dacă un PDB nu permite evacuarea, drain-ul așteaptă. `--force` e necesar pentru
pod-urile fără controller, care după evacuare nu mai revin.

### Helm
Package manager: un **chart** (template-uri + `values.yaml`) instalat devine un **release**, cu istoric de revizii.
```bash
helm repo add bitnami https://charts.bitnami.com/bitnami && helm repo update
helm search repo nginx [--versions]
helm show values bitnami/nginx > values.yaml
helm install web bitnami/nginx -n web --create-namespace --set replicaCount=2 [-f values.yaml] [--version x.y.z]
helm upgrade web bitnami/nginx -n web --set replicaCount=3 [--reuse-values]
helm history web -n web ; helm rollback web 1 -n web
helm list -A ; helm uninstall web -n web
helm template web bitnami/nginx > out.yaml      # randează local, fără install
```

### Kustomize
Personalizare de YAML **fără template-uri**: o bază + overlay-uri care o modifică. E integrat în kubectl.
```yaml
# overlays/prod/kustomization.yaml
resources: [../../base]
namespace: prod
namePrefix: prod-
labels: [{ pairs: { env: prod } }]
images: [{ name: nginx, newTag: "1.27" }]
replicas: [{ name: web, count: 3 }]
patches: [{ path: patch.yaml }]
configMapGenerator: [{ name: cfg, literals: [MODE=prod] }]   # nume cu hash → rollout automat la schimbare
```
```bash
k kustomize overlays/prod     # vezi rezultatul
k apply -k overlays/prod
```

### Interfețe de extensie
- **CRI** (Container Runtime Interface): kubelet ↔ containerd/CRI-O. Debug cu `crictl ps -a`, `crictl logs`.
- **CNI** (Container Network Interface): configurare în `/etc/cni/net.d/`, binare în `/opt/cni/bin/`. Pod-urile primesc
  IP din pod CIDR, iar orice pod poate comunica direct cu orice alt pod, fără NAT.
- **CSI** (Container Storage Interface): driverele de storage (disk-uri cloud, NFS...) sunt plugin-uri separate.
  StorageClass-ul indică driverul prin `provisioner`.

### CRD și operatori
- **CRD** = definești un tip nou de resursă (`kind: Backup`). După asta, apiserver-ul îl stochează și îl servește ca pe
  orice altă resursă: `k get backups`, `k explain backup.spec`.
- **Operator** = CRD + un controller care urmărește acele obiecte și reconciliază starea reală cu cea dorită.
  Fără controller, un CR e doar date în etcd și nu face nimic.
```bash
k get crd ; k get crd backups.example.com -o yaml
k api-resources | grep example
```

### Admission controllers
Rulează după autorizare și înainte de scrierea în etcd. Sunt *mutating* (modifică obiectul) sau *validating* (îl
acceptă/respinge). Se activează din flag-ul `--enable-admission-plugins` în `kube-apiserver.yaml`. Exemple: LimitRanger,
ResourceQuota, NodeRestriction, PodSecurity.

---

## 3. Workloads & Scheduling (15%)

### Controllere
| Obiect | Când |
|---|---|
| **Deployment** | aplicații stateless; gestionează ReplicaSet-uri, rolling update, rollback |
| **StatefulSet** | identitate stabilă: nume `web-0`, `web-1`, PVC per replică (`volumeClaimTemplates`), pornire ordonată, headless Service |
| **DaemonSet** | câte un pod pe fiecare nod (agenți de log, CNI, kube-proxy) |
| **Job** | rulează până la terminare. `completions`, `parallelism`, `backoffLimit`, `activeDeadlineSeconds` |
| **CronJob** | Job pe program cron. `schedule`, `successfulJobsHistoryLimit`, `concurrencyPolicy` |

### Rolling update și rollback
- `RollingUpdate` (implicit): `maxSurge` (pod-uri în plus peste replici) și `maxUnavailable` (pod-uri care pot lipsi), ambele 25% implicit.
- `Recreate`: oprește toate pod-urile vechi, apoi le pornește pe cele noi (cu downtime).
```bash
k set image deploy/web nginx=nginx:1.27
k rollout status deploy/web
k rollout history deploy/web [--revision=2]
k rollout undo deploy/web [--to-revision=1]
k rollout pause/resume deploy/web
k annotate deploy/web kubernetes.io/change-cause="upgrade 1.27"   # apare în history
```
**De ce merge rollback-ul:** fiecare modificare în pod template creează un ReplicaSet nou, iar cele vechi rămân cu 0
replici. Undo înseamnă scalarea înapoi a unui RS vechi.

### ConfigMap și Secret
- Consum: `env.valueFrom` (o cheie), `envFrom` (toate cheile), volum (fiecare cheie devine un fișier).
- **Volumele se actualizează automat** (după ~1 minut). **Variabilele de mediu nu**: pod-ul trebuie repornit. `subPath` nu
  primește actualizări.
- Secret = base64, **nu criptare**. Criptarea la nivel de etcd se face cu `EncryptionConfiguration` pe apiserver.
```bash
k create cm cfg --from-literal=A=1 --from-file=app.conf
k create secret generic db --from-literal=pass=x
k create secret tls t --cert=c.crt --key=c.key
```

### Resurse și QoS
- `requests` = cât rezervă scheduler-ul pentru pod (pe baza lor se face plasarea). `limits` = plafonul de consum la runtime.
- Depășirea limitei de CPU → **throttling**. Depășirea limitei de memorie → **OOMKilled**.
- QoS: **Guaranteed** (requests = limits pe toate containerele), **Burstable** (are măcar un request), **BestEffort**
  (fără nimic). Când nodul rămâne fără memorie, primele evacuate sunt BestEffort, apoi Burstable.
- **LimitRange** = valori default/min/max per container într-un namespace. **ResourceQuota** = total per namespace. Când
  există o quota pe CPU/memorie, pod-urile fără requests sunt **respinse** (vezi `k describe rs`).

### Autoscaling
- **HPA** (`autoscaling/v2`): scalează numărul de replici după metrici. Are nevoie de **metrics-server** și de
  **requests** pe containere, pentru că procentul se calculează din request.
  `k autoscale deploy web --min=2 --max=10 --cpu-percent=70`
- **VPA**: ajustează requests/limits. Nu e instalat implicit, e un add-on.
- **In-place resize**: modifici resursele unui pod fără să-l recreezi (`k patch pod ... --subresource resize`).

### Self-healing
- `restartPolicy`: Always (implicit), OnFailure, Never (la Job-uri, doar ultimele două).
- **Probes:**
  - **liveness**: dacă pică, kubelet repornește containerul.
  - **readiness**: dacă pică, pod-ul e scos din endpoints-urile Service-ului, dar nu e repornit.
  - **startup**: blochează celelalte probe până când aplicația a pornit (pentru aplicații care pornesc greu).
  - Tipuri: `httpGet`, `tcpSocket`, `exec`, `grpc`.
- Controllerele recreează pod-urile șterse. Static pod-urile sunt recreate de kubelet.

### Multi-container
- **initContainers**: rulează secvențial, până la terminare, înaintea containerelor principale.
- **Sidecar nativ**: un `initContainer` cu `restartPolicy: Always`. Pornește înaintea aplicației, rulează tot timpul, se
  oprește după ea și nu blochează terminarea Job-urilor.
- Containerele din același pod împart rețeaua (comunică pe `localhost`) și volumele.

### Scheduling
| Mecanism | Efect |
|---|---|
| `nodeName` | ocolește scheduler-ul complet (merge chiar și cu scheduler-ul căzut) |
| `nodeSelector` | nodul trebuie să aibă label-urile cerute (egalitate simplă) |
| `nodeAffinity` | `requiredDuringScheduling...` (obligatoriu) / `preferred...` (cu weight); operatori In, NotIn, Exists, Gt, Lt |
| `podAffinity` / `podAntiAffinity` | lângă / departe de alte pod-uri, după `topologyKey` (ex. `kubernetes.io/hostname`) |
| taints + tolerations | nodul respinge pod-urile care nu au toleration-ul potrivit → [tolerations.md](tolerations.md) |
| `topologySpreadConstraints` | distribuie pod-urile uniform pe zone/noduri (`maxSkew`) |
| **PriorityClass** | pod-urile cu prioritate mare pot evacua (preempt) pod-uri cu prioritate mică când nu încap |

Regulă: **taint = nodul respinge**, **affinity = pod-ul atrage**. Pentru „doar pod-urile X pe nodul Y” ai nevoie de ambele.
`IgnoredDuringExecution` înseamnă că regula se verifică doar la plasare: dacă label-ul nodului se schimbă ulterior, pod-ul rămâne.

---

## 4. Services & Networking (20%)

> Procedura de depanare, pas cu pas: [`networking-troubleshooting.md`](networking-troubleshooting.md).

### Modelul de rețea
Fiecare pod are IP propriu. Toate pod-urile comunică între ele direct, fără NAT. Asta o asigură CNI-ul. IP-urile
pod-urilor se schimbă la recreare, de aceea există Services.

### Services
Un Service = IP virtual stabil + nume DNS. **Selectorul** alege pod-urile, iar controllerul scrie IP-urile lor în
**EndpointSlices**. kube-proxy programează nodurile să trimită traficul spre ele.

| Tip | Acces |
|---|---|
| **ClusterIP** (implicit) | doar din interiorul clusterului |
| **NodePort** | ClusterIP + port 30000–32767 deschis pe **fiecare** nod |
| **LoadBalancer** | NodePort + load balancer extern (cloud) |
| **ExternalName** | doar un CNAME DNS spre un nume extern; fără proxy |
| **Headless** (`clusterIP: None`) | fără IP virtual: DNS-ul întoarce direct IP-urile pod-urilor (StatefulSet) |

- `port` = portul Service-ului, `targetPort` = portul containerului, `nodePort` = portul de pe nod.
- **Service fără endpoints** → selectorul nu se potrivește cu label-urile pod-urilor, sau pod-urile nu sunt Ready (pică readiness).
```bash
k expose deploy web --port=80 --target-port=8080 [--type=NodePort]
k get endpointslices -l kubernetes.io/service-name=web
```
API-ul vechi `Endpoints` e deprecated în favoarea `EndpointSlice`, dar `k get ep` încă funcționează.

### DNS (CoreDNS)
- Service: `<svc>.<ns>.svc.cluster.local`. Din același namespace ajunge doar `<svc>`, din alt namespace `<svc>.<ns>`.
- Pod: `<ip-cu-liniuțe>.<ns>.pod.cluster.local`. Pod-uri din StatefulSet: `<pod>.<headless-svc>.<ns>.svc.cluster.local`.
- Pod-urile primesc în `/etc/resolv.conf` adresa Service-ului `kube-dns` și domeniile de căutare.
- Configurare: ConfigMap-ul `coredns` din `kube-system` (Corefile).
- Test: `k run t --image=busybox:1.36 --rm -it --restart=Never -- nslookup web.dev`

### NetworkPolicy
- **Implicit, tot traficul e permis.** Când o politică selectează un pod pe o direcție (Ingress/Egress), pod-ul devine
  **izolat** pe acea direcție și trece doar traficul permis explicit.
- Politicile sunt **aditive**: nu există deny explicit, se face reuniunea a tot ce e permis.
- Logica selectorilor:
  ```yaml
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {team: a}}   # UN element cu ambele câmpuri = AND
      podSelector: {matchLabels: {app: api}}
  - from:
    - namespaceSelector: {matchLabels: {team: a}}   # DOUĂ elemente = OR
    - podSelector: {matchLabels: {app: api}}
  ```
  Diferența e o singură liniuță `-`, cea mai frecventă capcană.
- Default deny: `podSelector: {}` + `policyTypes: [Ingress, Egress]`, fără reguli.
- Un egress deny blochează și **DNS-ul**: permite explicit UDP și TCP 53 spre kube-dns.
- Namespace-urile au automat label-ul `kubernetes.io/metadata.name=<nume>`, util în `namespaceSelector`.
- Funcționează doar dacă CNI-ul are suport (Calico, Cilium. Flannel nu are).

### Ingress
Routing HTTP(S) L7 după host/path spre Services. **Are nevoie de un Ingress controller** instalat (ex. ingress-nginx).
Obiectul Ingress singur nu face nimic.
```bash
k create ingress web --class=nginx --rule="app.example.com/api*=api-svc:80"   # * → pathType Prefix
```
`pathType`: `Prefix` (după segmente de path) sau `Exact`. TLS: secret de tip `tls` + secțiunea `tls:` în Ingress.

### Gateway API (succesorul Ingress)
Separă responsabilitățile pe roluri:
| Resursă | Cine o gestionează | Ce definește |
|---|---|---|
| **GatewayClass** | furnizorul infrastructurii | ce controller implementează gateway-urile |
| **Gateway** | operatorul clusterului | listener-ele: port, protocol, hostname, TLS, ce namespace-uri pot atașa rute |
| **HTTPRoute** | dezvoltatorul aplicației | `parentRefs` (la ce Gateway se atașează), reguli de match (path, header), `backendRefs` (Services, cu `weight` pentru canary) |

Verificare: `k get gateway` (PROGRAMMED=True), `k describe httproute` (Accepted / ResolvedRefs în status).

---

## 5. Storage (10%)

### Volume în pod
- `emptyDir`: temporar, are durata de viață a pod-ului; folosit pentru a partaja fișiere între containere.
- `hostPath`: un director de pe nod; datele sunt legate de acel nod.
- `configMap` / `secret` / `projected`: configurare montată ca fișiere.
- `persistentVolumeClaim`: storage persistent.

### PV, PVC, StorageClass
- **PV** = o bucată de storage (resursă cluster-scoped, creată de admin sau dinamic).
- **PVC** = cererea unui pod (namespaced): „vreau 1Gi, RWO, de clasa X”.
- **StorageClass** = rețeta pentru **provisioning dinamic**: un PVC care cere clasa X declanșează crearea automată a unui PV
  de către `provisioner` (driverul CSI).
- Binding PV↔PVC: `storageClassName`, `accessModes` și capacitatea (PV ≥ cerere) trebuie să se potrivească. Un PV se leagă
  de un singur PVC.
- StorageClass default: adnotarea `storageclass.kubernetes.io/is-default-class: "true"`. PVC-urile fără `storageClassName`
  primesc clasa default. Cu `storageClassName: ""` explicit, PVC-ul nu folosește nicio clasă, deci doar binding static pe un PV existent.

### Access modes
| Mod | Sens |
|---|---|
| RWO — ReadWriteOnce | read-write montat de **un nod** (mai multe pod-uri pe același nod pot folosi volumul) |
| ROX — ReadOnlyMany | read-only, mai multe noduri |
| RWX — ReadWriteMany | read-write, mai multe noduri (NFS, CephFS...) |
| RWOP — ReadWriteOncePod | read-write, **un singur pod** |

### Reclaim policy (ce se întâmplă cu PV-ul după ștergerea PVC-ului)
- **Delete** (implicit la provisioning dinamic): se șterge și PV-ul, și storage-ul din spate.
- **Retain**: PV-ul rămâne `Released`, cu datele. Ca să-l refolosești, ștergi `spec.claimRef` din PV (sau recreezi PV-ul).
- `Recycle`: deprecated.

### Alte câmpuri importante
- `volumeBindingMode: WaitForFirstConsumer`: PVC-ul rămâne `Pending` până apare un pod care îl folosește, ca volumul să fie
  creat pe nodul/zona pod-ului. **E normal**, nu e o eroare.
- `allowVolumeExpansion: true` în StorageClass → poți mări PVC-ul editând `spec.resources.requests.storage`. Micșorarea
  nu e posibilă.
- PVC `Pending`: clasa lipsește sau e greșită, accessModes sau capacitatea nu se potrivesc cu niciun PV, sau e `WaitForFirstConsumer`.

---

## 6. Troubleshooting (30%)

### Metoda
1. **Unde s-a oprit lanțul?** (vezi „Ce se întâmplă la create” de mai sus)
2. `k get` → `k describe` (**Events** la final) → `k logs`
3. Dacă `kubectl` nu merge sau problema e pe nod → `ssh` pe nod: `systemctl`, `journalctl`, `crictl`

Tabelul simptom → comenzi e în [tips.md](tips.md#unde-te-uiți-când-ceva-e-stricat).

### Noduri
- `NotReady` → kubelet oprit sau stricat, ori CNI-ul lipsește. `systemctl status kubelet`, `journalctl -u kubelet -n 50 --no-pager`.
- Config kubelet: `/var/lib/kubelet/config.yaml`. Flag-uri: drop-in-ul systemd + `/var/lib/kubelet/kubeadm-flags.env`.
  După modificarea unit-ului: `systemctl daemon-reload && systemctl restart kubelet`.
- `Conditions` din `k describe node`: MemoryPressure, DiskPressure, PIDPressure. Când apar, nodul evacuează pod-uri.

### Componente control plane
- Sunt static pods → manifest în `/etc/kubernetes/manifests/`. O greșeală în manifest (flag greșit, path greșit, YAML
  invalid) → pod-ul nu pornește.
- Cu apiserver-ul căzut, `kubectl` nu funcționează: folosește `crictl ps -a` și `crictl logs <id>` sau `/var/log/pods/`.
- Flag-uri de verificat: path-uri de certificate, `--etcd-servers`, porturi, `--kubeconfig` la scheduler/controller-manager.

### Aplicații
| Stare | Unde te uiți |
|---|---|
| `Pending` | Events: resurse insuficiente, taint netolerat, nodeSelector/affinity, PVC nelegat, quota |
| `ImagePullBackOff` / `ErrImagePull` | numele sau tag-ul imaginii, registry privat fără `imagePullSecrets` |
| `CrashLoopBackOff` | `k logs <pod> -p` (logul instanței anterioare), command/args greșite, config lipsă, liveness probe |
| `OOMKilled` | limită de memorie prea mică (`Last State` în describe) |
| `CreateContainerConfigError` | ConfigMap/Secret/cheie referită care nu există |
| Running, dar nu e Ready | readiness probe pică |

### Logs și output streams
- Containerele scriu pe **stdout/stderr**, iar kubelet salvează în `/var/log/pods/<ns>_<pod>_<uid>/<container>/`
  (symlink-uri în `/var/log/containers/`).
- `k logs <pod> [-c <container>] [--all-containers] [-p] [-f] [--since=1h] [--tail=50]`, `k logs deploy/web`, `k logs -l app=web`.
- Dacă aplicația scrie într-un fișier, nu pe stdout, un sidecar poate face `tail -f` pe fișier, ca logurile să ajungă în `k logs`.

### Monitorizarea resurselor
- `k top nodes`, `k top pods -A --sort-by=memory [--containers]`. Necesită **metrics-server**.
- Fără metrics-server: `error: Metrics API not available`, iar HPA-ul afișează `<unknown>`.

### Networking
- Service care nu răspunde → endpoints goale? (selector/label-uri, readiness) → `targetPort` corect? → există o NetworkPolicy? → kube-proxy funcționează?
- DNS → pod-urile CoreDNS rulează? Service-ul `kube-dns` are endpoints? Corefile e valid? Există un egress deny?
- Test din cluster: `k run t --image=busybox:1.36 --rm -it --restart=Never -- wget -qO- -T2 web.dev:80`
