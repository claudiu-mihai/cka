# Networking — troubleshooting pas cu pas (v1.35)

Teoria (modelul de rețea, tipuri de Service, NetworkPolicy, Gateway API) e în `teorie.md` §4.
Aici e **procedura**: ce verifici, în ce ordine și de ce, când „nu merge rețeaua”.

## 0. Modelul mental: drumul unui request

```
pod client
  │ 1. DNS: "echo.edge" → /etc/resolv.conf → Service kube-dns (CoreDNS) → ClusterIP
  │ 2. NetworkPolicy egress pe pod-ul client (Calico)
  ▼
ClusterIP:port            ← nu există nicio interfață cu IP-ul ăsta: e doar o regulă iptables/nftables
  │ 3. kube-proxy a scris regula DNAT ClusterIP:port → podIP:targetPort
  ▼
EndpointSlice             ← lista de pod-uri Ready care se potrivesc cu selector-ul Service-ului
  │ 4. CNI (Calico) rutează pachetul spre nodul pod-ului
  │ 5. NetworkPolicy ingress pe pod-ul destinație
  ▼
pod server, containerul ascultă pe targetPort
```

**De ce contează:** fiecare săgeată e un loc unde se poate rupe. Testând **fiecare segment separat**
(pod IP direct → ClusterIP → nume DNS) afli exact unde e ruptura, în loc să ghicești.

Regula de aur: **lucrează de la destinație spre sursă.** Dacă pod-ul server nu răspunde nici pe IP-ul lui,
n-are rost să te uiți la DNS sau NetworkPolicy.

---

## 1. Pod-ul de test (fă-l corect, altfel depanezi comanda de test)

```bash
# shell interactiv, în namespace-ul potrivit (contează pentru DNS scurt și NetworkPolicy!)
k run tmp -n edge --image=busybox:1.36 --restart=Never --rm -it -- sh

# o singură comandă, iese singur
k run tmp -n edge --image=busybox:1.36 --restart=Never --rm -it -- wget -qO- -T2 http://echo
```

| Flag | De ce |
|---|---|
| `--restart=Never` | **obligatoriu** pentru comenzi scurte. Implicit e `Always`: comanda se termină, kubelet repornește containerul, `-it` nu mai prinde output-ul și terminalul pare blocat |
| `--rm` | șterge pod-ul la ieșire. Dacă întrerupi cu Ctrl+C, rămâne: `k delete pod tmp $now` |
| `-n <ns>` | testul trebuie să vină **din namespace-ul și cu label-urile** pe care le vizează enunțul (NetworkPolicy!) |
| `-l app=frontend` | adaugă label-uri pod-ului de test, ca să simulezi un client anume |

`wget` în busybox: `-q` liniștit, `-O-` scrie răspunsul pe stdout, `-T2` timeout 2s.
⚠️ `-s` = `--spider`: nu descarcă nimic, deci nu vezi răspunsul.

Codul de ieșire îți spune unde e problema:

| Mesaj | Înseamnă |
|---|---|
| `bad address 'echo'` | **DNS** (pasul 4) |
| `download timed out` / se blochează | pachetul se pierde: **NetworkPolicy**, kube-proxy sau CNI |
| `Connection refused` | ai ajuns la un IP, dar nimeni nu ascultă pe port: **targetPort / containerPort greșit**, sau Service fără endpoints |
| `server returned error: HTTP/1.1 404` | rețeaua merge, e problemă de aplicație/path (ex. regulă Ingress/HTTPRoute) |

---

## 2. Pasul 1 — pod-ul server: rulează și ascultă pe portul corect?

```bash
k get pod -n edge -o wide --show-labels       # Running? READY 1/1? IP? nod? label-uri?
k describe pod -n edge <pod>                  # Events: readiness probe failed? restarts?
k logs -n edge <pod>                          # aplicația a pornit? pe ce port spune că ascultă?
```

Testează **direct pe IP-ul pod-ului**, ocolind Service, DNS și kube-proxy:

```bash
k run tmp -n edge --image=busybox:1.36 --restart=Never --rm -it -- wget -qO- -T2 http://<podIP>:<port>
```

- Merge → pod-ul e OK, problema e mai sus (Service / DNS / policy). Mergi la pasul 2.
- `Connection refused` → aplicația nu ascultă pe portul ăla. Verifică în container:
  `k exec -n edge <pod> -- netstat -tlnp` (sau `ss -tlnp`). `containerPort` din spec e **doar informativ**:
  nu deschide nimic, contează portul pe care ascultă efectiv procesul.
- Timeout → NetworkPolicy ingress pe server (pasul 5) sau CNI (pasul 7).

---

## 3. Pasul 2 — Service și EndpointSlice

```bash
k get svc -n edge echo -o wide                       # ClusterIP, port, SELECTOR
k get endpointslice -n edge -l kubernetes.io/service-name=echo
k describe svc -n edge echo                          # Endpoints: <none> = problema e aici
```

**Endpoints goale** = Service-ul nu găsește niciun pod Ready. Trei cauze, în ordinea frecvenței:

1. **Selector ≠ label-uri.** Compară literă cu literă:
   ```bash
   k get svc echo -n edge -o jsonpath='{.spec.selector}{"\n"}'
   k get pod -n edge -l app=echo        # același selector; dacă nu întoarce nimic, ai găsit problema
   ```
2. **Pod-urile nu sunt Ready** (readiness probe pică): doar pod-urile Ready intră în endpoints.
3. **Namespace diferit:** Service-ul selectează pod-uri **doar din namespace-ul lui**.

**Endpoints există, dar tot nu merge** → verifică maparea de porturi:

```
Service  port: 80  ──►  targetPort: 8080  ──►  procesul din container ascultă pe 8080
```

- `targetPort` poate fi **un nume** (`targetPort: http`) → trebuie să existe un `ports[].name: http` în pod.
- Lipsă `targetPort` → implicit egal cu `port`.
- NodePort: `nodePort` (30000–32767) → `port` → `targetPort`.

Reparare rapidă: `k edit svc echo -n edge` sau recreezi cu
`k expose deploy echo -n edge --port=80 --target-port=8080 $do`.

---

## 4. Pasul 3 — ClusterIP: merge IP-ul de pod, dar nu și ClusterIP-ul?

```bash
k run tmp -n edge --image=busybox:1.36 --restart=Never --rm -it -- wget -qO- -T2 http://<ClusterIP>:80
```

Dacă **pod IP merge, ClusterIP nu** (iar endpoints sunt corecte) → problema e la **kube-proxy**,
care traduce ClusterIP în pod IP. Fără el, ClusterIP-ul e un IP la care nu răspunde nimeni.

```bash
k -n kube-system get ds kube-proxy
k -n kube-system get pod -l k8s-app=kube-proxy -o wide   # Running pe toate nodurile?
k -n kube-system logs -l k8s-app=kube-proxy --tail=20    # pentru CrashLoop: adaugă --previous pe un pod
k -n kube-system get cm kube-proxy -o yaml               # config.conf: mode, clusterCIDR, kubeconfig
```

Ce cauți:
- **CrashLoopBackOff** → aproape mereu config greșit în ConfigMap-ul `kube-proxy` (câmp invalid, mod
  greșit, cale greșită). Citește logul `--previous`: spune exact ce câmp nu-i place.
  După ce repari ConfigMap-ul, pod-urile trebuie recreate ca să-l citească:
  `k -n kube-system rollout restart ds kube-proxy`.
- DaemonSet cu 0 pod-uri pe un nod → taint-uri / nodeSelector.

Pe nod (`cka ssh cka-worker`) poți vedea regulile scrise de kube-proxy:

```bash
iptables -t nat -L KUBE-SERVICES -n | grep <ClusterIP>     # mode: iptables (în lab)
nft list ruleset | grep <ClusterIP>                        # mode: nftables
```

Nicio regulă pentru ClusterIP-ul tău → kube-proxy nu rulează sau nu ajunge la API server.

---

## 5. Pasul 4 — DNS

```bash
k run tmp -n edge --image=busybox:1.36 --restart=Never --rm -it -- sh
# în pod:
cat /etc/resolv.conf                       # nameserver = ClusterIP-ul kube-dns; search edge.svc.cluster.local ...
nslookup echo                              # nume scurt: merge DOAR din același namespace
nslookup echo.edge                         # din alt namespace
nslookup echo.edge.svc.cluster.local       # FQDN, merge de oriunde
nslookup kubernetes.default                # dacă nici ăsta nu merge, DNS-ul e stricat global
```

| Rezultat | Ce urmează |
|---|---|
| Doar numele scurt pică, FQDN merge | testezi din alt namespace; folosește `svc.ns` |
| Nimic nu se rezolvă, nici `kubernetes.default` | CoreDNS (mai jos) |
| Timeout la `nslookup`, dar CoreDNS e OK | NetworkPolicy blochează egress spre DNS (pasul 5) |
| `resolv.conf` are alt nameserver | `clusterDNS` din config-ul kubelet sau `dnsPolicy` al pod-ului |

CoreDNS:

```bash
k -n kube-system get deploy coredns
k -n kube-system get pod -l k8s-app=kube-dns -o wide     # Running? Ready?
k -n kube-system logs -l k8s-app=kube-dns --tail=30      # erori de parsare Corefile, "plugin/loop"
k -n kube-system get svc kube-dns                         # ClusterIP 10.96.0.10, port 53 UDP + TCP
k -n kube-system get endpointslice -l kubernetes.io/service-name=kube-dns
k -n kube-system get cm coredns -o yaml                   # Corefile: cluster.local, forward, typo-uri
```

- Corefile stricat (typo, zonă greșită în loc de `cluster.local`) → CoreDNS nu pornește sau răspunde
  NXDOMAIN. După editare: `k -n kube-system rollout restart deploy coredns`.
- Service-ul `kube-dns` cu selector greșit → endpoints goale → pasul 2 aplicat pe kube-system.
- Pe nod: `grep -A2 clusterDNS /var/lib/kubelet/config.yaml` trebuie să fie ClusterIP-ul `kube-dns`.
  Schimbat → `systemctl restart kubelet`, iar pod-urile existente trebuie recreate.

---

## 6. Pasul 5 — NetworkPolicy

```bash
k get netpol -A
k describe netpol -n edge <nume>     # arată clar "Allowing ingress traffic... To Port... From..."
k get ns --show-labels               # pentru namespaceSelector
k get pod -n edge --show-labels      # pentru podSelector
```

Regulile care rezolvă 90% din probleme:

1. **Fără nicio policy, totul e permis.** Un pod devine izolat pe o direcție (ingress/egress) doar când
   o policy îl selectează **și** are acea direcție în `policyTypes`.
2. Policy-urile sunt **doar aditive** (ca RBAC): nu există „deny” explicit, se face uniunea a ce permit.
3. `podSelector: {}` = **toate** pod-urile din namespace-ul policy-ului.
4. **Egress restricționat ⇒ trebuie permis și DNS-ul:** UDP **și** TCP 53 spre kube-dns.
   Altfel simptomul e `bad address`, nu timeout la aplicație.
   ```yaml
   egress:
   - to:
     - namespaceSelector:
         matchLabels: {kubernetes.io/metadata.name: kube-system}
       podSelector:
         matchLabels: {k8s-app: kube-dns}
     ports:
     - {protocol: UDP, port: 53}
     - {protocol: TCP, port: 53}
   ```
5. **AND vs OR**, capcana clasică:
   ```yaml
   from:                                # UN element: namespace-ul X **ȘI** pod-ul cu role=fe
   - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: x}}
     podSelector: {matchLabels: {role: fe}}

   from:                                # DOUĂ elemente: ORICE din ns X **SAU** role=fe din ns-ul policy-ului
   - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: x}}
   - podSelector: {matchLabels: {role: fe}}
   ```
6. `namespaceSelector` folosește **label-uri de namespace**, nu numele. Fiecare namespace are automat
   `kubernetes.io/metadata.name=<nume>`, deci folosește-l.
7. `ports` din policy = portul **pod-ului** (`targetPort`), nu portul Service-ului.

Test: pornește pod-ul de test **cu label-urile și în namespace-ul** clientului permis, apoi cu unele
greșite. Trebuie să meargă în primul caz și să dea timeout în al doilea.

```bash
k run tmp -n frontend -l role=fe --image=busybox:1.36 --restart=Never --rm -it -- wget -qO- -T2 http://echo.edge
```

---

## 7. Pasul 6 — Ingress / Gateway API / NodePort (traficul din afara clusterului)

**NodePort:**
```bash
k get svc -n edge echo                 # 80:30080/TCP
curl http://<IP-nod>:30080             # din afara clusterului. În lab: http://localhost:30080 (mapat de kind)
```

**Ingress:**
```bash
k get ingressclass                     # există un controller? fără controller, Ingress-ul nu face nimic
k get ingress -A
k describe ingress -n edge <nume>      # Rules: host / path → backend service:port; backend-uri <error>?
```
- `ingressClassName` trebuie să existe în `k get ingressclass`.
- `backend.service.port.number` = **portul Service-ului**, nu targetPort.
- `pathType: Prefix` vs `Exact`; `host` contează (testează cu `curl -H 'Host: app.example.com' ...`).

**Gateway API:**
```bash
k get gatewayclass                      # ACCEPTED=True?
k get gateway -A                        # PROGRAMMED=True? ADDRESS?
k describe gateway -n edge <gw>         # Listeners: port, protocol, hostname, allowedRoutes
k get httproute -A
k describe httproute -n edge <route>    # Status → Parents → Conditions: Accepted, ResolvedRefs
```
- `Accepted=False` → `parentRefs` greșit (nume/namespace gateway, `sectionName`) sau `allowedRoutes`
  nu permite namespace-ul rutei.
- `ResolvedRefs=False` → `backendRefs` spre un Service inexistent / port greșit, sau Service în alt
  namespace fără `ReferenceGrant`.
- Condițiile din `status` sunt cel mai rapid indiciu: citește-le înainte să modifici ceva.

---

## 8. Pasul 7 — nod și CNI (pod-urile nu primesc rețea deloc)

Simptome: nod `NotReady`, pod-uri blocate în `ContainerCreating`, Events cu
`network plugin is not ready: cni config uninitialized` sau `failed to setup network for sandbox`.

```bash
k get nodes -o wide
k describe node <nod> | grep -A5 Conditions          # Ready=False, mesaj despre CNI
k -n kube-system get pod -l k8s-app=calico-node -o wide
k get pod -A -o wide | grep -v Running               # ce nu rulează și pe ce nod
```

Pe nod (`cka ssh <nod>`):
```bash
ls /etc/cni/net.d/                     # config CNI (gol = niciun CNI instalat)
ls /opt/cni/bin/                       # binarele plugin-urilor
journalctl -u kubelet --no-pager | tail -30
sysctl net.ipv4.ip_forward             # trebuie 1 (pe VM-urile kubeadm)
```

- Cluster nou cu `kubeadm init` → nodurile sunt `NotReady` până instalezi un CNI. E normal, nu e o eroare.
- `podSubnet` din `kubeadm init --pod-network-cidr` trebuie să coincidă cu CIDR-ul din config-ul CNI-ului.
- Pod-urile de pe noduri diferite nu se văd, dar pe același nod da → rutarea CNI între noduri
  (calico-node pe nodul respectiv, firewall).

---

## 9. Tabel rapid: simptom → unde te uiți

| Simptom | Cauză probabilă | Comandă |
|---|---|---|
| `k run ... -it` stă și nu afișează nimic | lipsește `--restart=Never` | `k get pod tmp` → Error/CrashLoop |
| `bad address` | DNS: CoreDNS sau egress 53 blocat | `nslookup kubernetes.default`, `k get netpol` |
| `Connection refused` pe ClusterIP | endpoints goale sau targetPort greșit | `k get endpointslice`, `k describe svc` |
| Timeout pe ClusterIP, pod IP merge | kube-proxy | `k -n kube-system get pod -l k8s-app=kube-proxy` |
| Timeout și pe pod IP | NetworkPolicy ingress sau CNI | `k get netpol -n <ns>`, calico-node |
| Merge din ns-ul serviciului, nu din altul | nume scurt DNS sau NetworkPolicy | FQDN, `namespaceSelector` |
| Service fără endpoints | selector ≠ labels, pod-uri neReady | `k get pod -l <selector>` |
| Ingress 404 / nu răspunde | ingressClass lipsă, host/path, port backend | `k describe ingress` |
| HTTPRoute nu merge | parentRefs / backendRefs | `k describe httproute` → Conditions |
| Nod NotReady, pod-uri în ContainerCreating | CNI | `/etc/cni/net.d`, `journalctl -u kubelet` |

## 10. Capcane la examen
- Lucrezi pe contextul corect? Primul rând din fiecare întrebare: `k config use-context ...`.
- Testezi **din namespace-ul corect**. Numele scurt `echo` merge doar din namespace-ul `edge`.
- După `k edit cm kube-proxy` / `coredns` nu se schimbă nimic până nu repornești pod-urile
  (`rollout restart`).
- Pod-urile de test rămase după Ctrl+C: `k get pod -A | grep tmp`, șterge-le cu `$now`.
- Verifică la final exact ce cere enunțul (un `wget` reușit din pod-ul indicat), nu doar că „pare OK”.
