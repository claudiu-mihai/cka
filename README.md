# Laborator CKA (Kubernetes v1.35)

Scenarii în stilul examenului, cu verificare automată, indicii și soluții explicate.

## Pornire
```bash
cd ~/devbox/cka
./cluster/up.sh          # o dată: mașina podman "cka" + cluster kind (1 cp + 2 workeri) + Calico, metrics-server, Gateway API
source env.sh            # în fiecare terminal: bash curat fără history (vezi Mod examen), KUBECONFIG izolat, alias k, $do, completare
cka list
```

## Cum exersezi
```bash
cka start 01             # pregătește scenariul și afișează enunțul (prefixul ajunge)
#   ... rezolvi cu k / cka ssh <nod> ...
cka check 01             # PASS/FAIL pe criterii
cka hint 01              # indiciu
cka solution 01          # soluția explicată + capcane
cka reset 01             # curăță (start-ul următor curăță oricum scenariul anterior)
cka exam                 # mock exam: 16 sarcini aleatoare, 120 min, prag 66%
cka exam time            # timpul rămas
cka exam check           # predai examenul și îl notezi (după final: rezultatul salvat)
```

### Mock exam: cronometru și protecții
- Timpul rămas apare în prompt (`[⏱ 87m]`, galben sub 30 min, roșu sub 10), în titlul ferestrei și în `cka exam time`.
  Notificări macOS la 30, 15, 5 și 1 minut.
- La final terminalele de examen se închid (ca la examenul real), examenul se notează singur, iar
  rezultatul rămâne în `.state/exam.result` (`cka exam check` îl afișează).
- `cka exam`, `cka start` și `cka reset` cer confirmare dacă un examen e în curs, ca să nu-l resetezi din greșeală.
- Test rapid al cronometrului: `CKA_EXAM_MINUTES=2 cka exam 3`.

### Mod examen (implicit: bash, fără history)
```bash
source env.sh            # din zsh: deschide un bash ≥4 curat, ca terminalul de la examen (pentru task-uri și mock exam)
#   history pornește gol, ↑ / Ctrl+R merg în sesiune, nimic nu se salvează pe disc
#   cka ssh <nod> nu salvează history nici pe noduri
exit                     # înapoi în zsh, cu history-ul tău neatins
CKA_EXAM=0 source env.sh # fără modul examen: rămâi în zsh, history normal
```

Fișierele de output cerute în enunțuri se scriu în `~/devbox/cka/work/<scenariu>/`.

În `cka exam` apare cel mult un scenariu care strică tot clusterul (apiserver, scheduler, controller-manager
sau kube-proxy). Dacă primești unul, rezolvă-l primul, altfel celelalte sarcini par stricate și ele.

## kubeadm (VM-uri reale)
Scenariile 25 (init + join) și 26 (upgrade 1.34 → 1.35) rulează pe 2 VM-uri Ubuntu (lima):
```bash
./vm/up.sh               # o dată (~5 min): cka-cp + cka-w1 cu containerd + kubeadm v1.34
cka start 25             # sau 26
cka ssh cka-cp
./vm/down.sh             # oprește VM-urile când nu le folosești (--delete le șterge)
```

## Oprire / resurse
- `./cluster/down.sh --stop` — șterge clusterul kind și oprește mașina podman `cka` (6 GB RAM eliberați).
- Mașina podman default (`podman-machine-default`) nu e atinsă.

## Fișiere
- `docs/tips.md` — trucuri de examen, path-uri, comenzi de memorat
- `tools/check-namespaces.sh` — verifică faptul că fiecare scenariu are namespace-ul lui (resetul unuia nu-l strică pe altul)
- `docs/networking-troubleshooting.md` — depanare rețea pas cu pas: pod → Service → kube-proxy → DNS → NetworkPolicy → Ingress/Gateway → CNI
- `docs/design.md`, `docs/plan.md` — designul laboratorului
- `scenarios/NN-*/` — `task.md`, `setup.sh`, `check.sh` (read-only), `hint.md`, `solution.md`, `reset.sh`
