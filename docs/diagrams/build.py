import json, re, pathlib
from xml.dom import minidom

S = pathlib.Path(__file__).resolve().parent
OUT = S

html1 = (S / 'cka-arhitectura.html').read_text()
css1 = re.search(r'<style>(.*?)</style>', html1, re.S).group(1)
VARS_CSS = css1[:css1.index('body {')]
SVG_CSS = css1[css1.index('/* elemente SVG */'):css1.index('/* panou */')]
STRIP_ATTRS = re.compile(r' tabindex="0" role="button" data-k="[^"]*"(?: data-sc="[^"]*")?')


def legend(y):
    items = [('k-cp', 'plan de control'), ('k-data', 'date'), ('k-node', 'agent de nod'), ('k-net', 'rețea'), ('box', 'workload')]
    x, s = 30, ''
    for cls, label in items:
        s += f'<rect class="{cls}" x="{x}" y="{y - 11}" width="14" height="14" rx="3"/><text class="sb" x="{x + 22}" y="{y}">{label}</text>'
        x += 22 + len(label) * 7 + 26
    return s


def standalone(inner, w, h, label):
    svg = f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{label}">
<title>{label}</title>
<style><![CDATA[{VARS_CSS}{SVG_CSS}
svg {{ color: var(--muted); }}
.bgr {{ fill: var(--card); stroke: var(--line); stroke-width: 1.5; }}
]]></style>
<rect class="bgr" x="1" y="1" width="{w - 2}" height="{h - 2}" rx="12"/>
{STRIP_ATTRS.sub('', inner)}
</svg>
'''
    minidom.parseString(svg)  # validare XML
    return svg


# ---------- schema 1: laboratorul ----------
def lab_worker(x, name):
    chips = [('kubelet', 'k-node'), ('kube-proxy', 'k-net'), ('calico-node', 'k-net'), ('containerd', 'k-node')]
    s = (f'<rect class="nodebox" x="{x}" y="380" width="400" height="176" rx="14"/>'
         f'<text class="nm" x="{x + 20}" y="406">{name}</text>'
         f'<text class="sb" x="{x + 150}" y="406">nod kind · 10.89.0.x</text>')
    for i, (label, cls) in enumerate(chips):
        cx = x + 20 + i * 92
        s += (f'<g class="c"><rect class="{cls}" x="{cx}" y="424" width="84" height="40" rx="7"/>'
              f'<text class="nm" x="{cx + 42}" y="449" text-anchor="middle" style="font-size:11px">{label}</text></g>')
    s += f'<text class="sb" x="{x + 20}" y="490">pods</text>'
    for i in range(4):
        cx = x + 20 + i * 92
        s += (f'<rect class="box" x="{cx}" y="498" width="84" height="40" rx="7"/>'
              f'<text class="sb" x="{cx + 42}" y="522" text-anchor="middle">pod</text>')
    return s


inner1 = re.search(r'<svg id="svg".*?>(.*)</svg>', html1, re.S).group(1)
inner1 = inner1.replace('<g id="workers"></g>', lab_worker(200, 'cka-worker') + lab_worker(620, 'cka-worker2'))
lab = standalone(inner1 + legend(660), 1040, 684,
                 'Schema clusterului din laboratorul CKA: kubectl vorbește doar cu kube-apiserver, care este singurul care scrie în etcd; '
                 'scheduler, controller-manager și agenții de nod își citesc și scriu starea prin apiserver.')
(OUT / 'arhitectura-lab.svg').write_text(lab)


# ---------- schema 2: cluster tipic ----------
def g(k, inner):
    return f'<g class="c" tabindex="0" role="button" data-k="{k}">{inner}</g>'


def box(x, y, w, h, cls, name, sub, k, rx=8):
    t = (f'<text class="nm" x="{x + w / 2}" y="{y + 24}" text-anchor="middle">{name}</text>'
         f'<text class="sb" x="{x + w / 2}" y="{y + 42}" text-anchor="middle">{sub}</text>')
    return g(k, f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}"/>{t}')


def chip(x, y, w, h, cls, label, k, fs=12):
    return g(k, f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="{h}" rx="6"/>'
                f'<text class="nm" x="{x + w / 2}" y="{y + h / 2 + 4}" text-anchor="middle" style="font-size:{fs}px">{label}</text>')


def line(x1, y1, x2, y2, both=False, dash=False):
    m = ' marker-start="url(#a)"' if both else ''
    d = ' stroke-dasharray="2 4"' if dash else ''
    e = '' if dash else ' marker-end="url(#a)"'
    return f'<line class="ln" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"{m}{e}{d}/>'


def lb(x, y, text, anchor='start'):
    return f'<text class="lb" x="{x}" y="{y}" text-anchor="{anchor}">{text}</text>'


p = '<defs><marker id="a" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0L8 4L0 8z" fill="currentColor"/></marker></defs>'
# legături
p += line(150, 58, 188, 58)
for cx in (141, 341, 541):
    p += line(340, 86, cx, 148)
p += line(226, 223, 256, 223, both=True) + line(426, 223, 456, 223, both=True)
p += line(345, 415, 345, 362)
p += line(1000, 86, 1000, 128) + line(1000, 186, 1000, 450)
p += line(755, 415, 755, 279) + line(895, 415, 895, 279, both=True)
for cx in (206, 546, 886):
    p += line(cx, 612, cx, 640, dash=True)

# plan de control
p += '<rect class="nodebox" x="30" y="110" width="630" height="250" rx="14"/>'
p += '<text class="nm" x="46" y="134">Plan de control</text>'
for i in range(3):
    x0 = 46 + 200 * i
    p += f'<rect class="box" x="{x0}" y="148" width="190" height="190" rx="10"/>'
    p += f'<text class="nm" x="{x0 + 12}" y="168">control-plane-{i + 1}</text>'
    for j, (cls, label, k) in enumerate([
            ('k-cp', 'kube-apiserver :6443', 'apiserver'), ('k-data', 'etcd :2379 / :2380', 'etcd'),
            ('k-cp', 'kube-scheduler', 'scheduler'), ('k-cp', 'controller-manager', 'cm'), ('k-node', 'kubelet', 'kubelet')]):
        p += chip(x0 + 10, 180 + 30 * j, 170, 26, cls, label, k)
p += '<text class="sb" x="46" y="352">scheduler, controller-manager: 1 lider</text>'
p += '<text class="sb" x="644" y="352" text-anchor="end">etcd stacked: 3 membri · Raft :2380 · cvorum = 2</text>'

# sus
p += box(30, 30, 120, 56, 'box', 'kubectl · CI', 'admin, pipeline', 'kubectl')
p += box(190, 30, 300, 56, 'k-cp', 'Load balancer API', 'VIP :6443 · HAProxy / LB cloud', 'lbapi')
p += box(910, 30, 150, 56, 'box', 'Utilizatori', 'internet', 'users')
p += box(910, 130, 150, 56, 'k-net', 'LB aplicații', 'type LoadBalancer', 'lbapp')
p += box(690, 225, 130, 52, 'box', 'Registry', 'imagini', 'registry')
p += box(830, 225, 130, 52, 'k-data', 'Storage', 'CSI · PV / PVC', 'storage')

# etichete
p += lb(169, 49, '6443', 'middle')
p += lb(502, 52, 'round-robin') + lb(502, 68, 'health check :6443/readyz')
p += lb(355, 392, 'kubelet · kube-proxy → API LB :6443')
p += lb(765, 350, 'pull') + lb(905, 350, 'CSI · mount')
p += lb(1010, 112, 'HTTPS :443') + lb(992, 300, 'ingress ctrl', 'end')

# workeri
p += '<rect class="nodebox" x="30" y="415" width="1030" height="210" rx="14"/>'
p += '<text class="nm" x="46" y="439">Noduri worker · scalezi orizontal, 3 … N</text>'
pods = [['app', 'app', 'app', 'coredns'], ['app', 'app', 'app', 'app'], ['app', 'app', 'app', 'ingress']]
for i in range(3):
    x0 = 46 + 340 * i
    p += f'<rect class="box" x="{x0}" y="452" width="320" height="160" rx="10"/>'
    p += f'<text class="nm" x="{x0 + 12}" y="472">worker-{i + 1}</text>'
    for j, (cls, label, k) in enumerate([('k-node', 'kubelet', 'kubelet'), ('k-net', 'kube-proxy', 'kproxy'),
                                         ('k-net', 'CNI', 'cniagent'), ('k-node', 'containerd', 'containerd')]):
        p += chip(x0 + 12 + 76 * j, 486, 68, 30, cls, label, k, fs=11)
    p += f'<text class="sb" x="{x0 + 12}" y="540">pods</text>'
    for j, kind in enumerate(pods[i]):
        cls, label = {'app': ('box', 'app'), 'coredns': ('k-net', 'CoreDNS'), 'ingress': ('k-net', 'ingress')}[kind]
        p += chip(x0 + 12 + 76 * j, 548, 68, 36, cls, label, kind if kind != 'app' else 'pod', fs=11)

# rețea
p += g('cni', '<rect class="strip" x="30" y="640" width="1030" height="36" rx="8"/>'
              '<text class="sb" x="545" y="662" text-anchor="middle">rețea de poduri (CNI: Calico, Cilium, Flannel) · 192.168.0.0/16 · fără NAT între poduri</text>')
p += legend(704)
inner2 = p
cap2 = ('Schema unui cluster Kubernetes de producție: trei noduri de control în spatele unui load balancer, etcd în cluster Raft, '
        'workeri care se scalează orizontal și două căi de trafic, API-ul pentru administratori și aplicațiile pentru utilizatori.')
(OUT / 'cluster-tipic.svg').write_text(standalone(inner2, 1090, 724, cap2))

K = {
    'kubectl': dict(name='kubectl și CI/CD', kind='client', color='--muted',
        role='Administratorul sau pipeline-ul. Nu vorbește niciodată direct cu un nod de control: se conectează la adresa stabilă a load balancer-ului.',
        detail='kubeconfig cu `server: https://<VIP-sau-DNS>:6443`',
        exam='Fiecare sarcină de la examen are propriul context. Rulează `kubectl config use-context ...` înainte de orice altceva.'),
    'lbapi': dict(name='Load balancer API', kind='plan de control', color='--cp-s',
        role='Adresa stabilă a API-ului. Împarte cererile între apiserver-ele sănătoase, deci dacă un nod cade, clienții nu observă. Kubelet-urile și kube-proxy se conectează tot prin el.',
        detail='HAProxy cu keepalived (VIP) on-prem sau LB de cloud · health check pe `:6443/readyz` · numele sau IP-ul LB trebuie să fie în SAN-urile certificatului apiserver',
        exam='`kubeadm init --control-plane-endpoint "VIP:6443" --upload-certs`, apoi `kubeadm join ... --control-plane` pe celelalte noduri de control.'),
    'apiserver': dict(name='kube-apiserver', kind='plan de control', color='--cp-s',
        role='Fără stare proprie: toate cele trei instanțe sunt active simultan și orice nod poate servi orice cerere. Fiecare vorbește cu etcd-ul de pe același nod.',
        detail='`:6443` · static pod în `/etc/kubernetes/manifests/kube-apiserver.yaml` · certificate în `/etc/kubernetes/pki`',
        exam='Dacă un apiserver cade, clusterul merge mai departe. Verifică expirarea cu `kubeadm certs check-expiration`.'),
    'etcd': dict(name='etcd', kind='date', color='--data-s',
        role='Baza de date a clusterului, ca cluster Raft cu 3 membri. În varianta stacked rulează pe aceleași noduri ca planul de control. Orice scriere cere acordul majorității.',
        detail='`:2379` client · `:2380` peer · 3 membri tolerează 1 pierdere, 5 membri tolerează 2 · varianta external etcd folosește noduri dedicate',
        exam='`etcdctl snapshot save` pentru backup, `etcdutl snapshot restore` pentru restore. Un număr par de membri nu crește toleranța la defecte.'),
    'scheduler': dict(name='kube-scheduler', kind='plan de control', color='--cp-s',
        role='Rulează pe toate nodurile de control, dar doar o instanță e lider activ. Celelalte așteaptă să preia lease-ul.',
        detail='leader election printr-un `Lease` în kube-system: `kubectl -n kube-system get lease`',
        exam='Dacă liderul dispare, altă instanță preia în câteva zeci de secunde. Podurile deja pornite nu sunt afectate.'),
    'cm': dict(name='kube-controller-manager', kind='plan de control', color='--cp-s',
        role='La fel ca scheduler-ul: o instanță lider, restul în așteptare. Rulează buclele Deployment → ReplicaSet → Pod, EndpointSlices, ciclul de viață al nodurilor.',
        detail='leader election prin `Lease` · flagul `--controllers` · `/etc/kubernetes/controller-manager.conf`',
        exam='În cloud, partea specifică furnizorului (load balancere, rute) rulează în cloud-controller-manager.'),
    'kubelet': dict(name='kubelet', kind='agent de nod', color='--node-s',
        role='Rulează pe fiecare nod, de control sau worker. Pornește podurile prin containerd, raportează starea și, pe nodurile de control, pornește static pods din `/etc/kubernetes/manifests`.',
        detail='serviciu systemd, nu pod · `:10250` · `/var/lib/kubelet/config.yaml` · `/etc/kubernetes/kubelet.conf`',
        exam='Nod NotReady: `systemctl status kubelet`, `journalctl -u kubelet`. După editarea unit-urilor, `systemctl daemon-reload`.'),
    'kproxy': dict(name='kube-proxy', kind='rețea', color='--net-s',
        role='Programează iptables sau nftables pe fiecare nod, ca ClusterIP-urile și NodePort-urile Service-urilor să ajungă la poduri. Nu face proxy pe date.',
        detail='DaemonSet în kube-system · config în ConfigMap `kube-proxy`',
        exam='Service cu endpoints, dar fără răspuns pe ClusterIP: verifică podurile și logurile kube-proxy.'),
    'cniagent': dict(name='Agent CNI', kind='rețea', color='--net-s',
        role='Dă IP-uri podurilor și programează rețeaua pe nod. Calico aplică și NetworkPolicy.',
        detail='DaemonSet (de exemplu `calico-node`) · fără CNI nodurile rămân NotReady',
        exam='NetworkPolicy funcționează doar dacă CNI-ul o aplică. Calico și Cilium o fac, Flannel singur nu.'),
    'containerd': dict(name='containerd', kind='agent de nod', color='--node-s',
        role='Container runtime-ul. Kubelet îi cere prin CRI să pornească și să oprească containerele.',
        detail='`/run/containerd/containerd.sock` · `crictl ps -a`, `crictl logs <id>`',
        exam='Când `kubectl` nu merge, `crictl` e instrumentul care funcționează și fără API.'),
    'pod': dict(name='Pods de aplicație', kind='workload', color='--muted',
        role='Workload-urile tale. Scheduler-ul le repartizează pe workeri; le scalezi orizontal cu replici sau cu HPA.',
        detail='`ImagePullBackOff` → imagine · `CreateContainerConfigError` → ConfigMap sau Secret · `CrashLoopBackOff` → `logs --previous` · `Pending` → scheduler sau resurse',
        exam='Începe cu `kubectl describe pod` și citește secțiunea Events.'),
    'coredns': dict(name='CoreDNS', kind='rețea', color='--net-s',
        role='DNS-ul clusterului, de obicei 2 replici pe noduri diferite, în spatele Service-ului `kube-dns` cu ClusterIP stabil.',
        detail='`:53` UDP și TCP · Deployment în kube-system · Corefile în ConfigMap `coredns`',
        exam='`bad address` sau `nslookup` care eșuează: verifică podurile CoreDNS și NetworkPolicy-urile de egress spre :53.'),
    'ingress': dict(name='Ingress controller', kind='rețea', color='--net-s',
        role='Primește traficul extern de la load balancer-ul aplicațiilor și îl dirijează după host și path către Service-uri. Alternativa modernă este Gateway API.',
        detail='de exemplu ingress-nginx, rulat ca Deployment sau DaemonSet · resurse `Ingress`, `Gateway`, `HTTPRoute`',
        exam='Ingress fără IP sau cu 404: verifică `ingressClassName`, backend-ul și endpoints-urile Service-ului.'),
    'lbapp': dict(name='Load balancer aplicații', kind='rețea', color='--net-s',
        role='Punctul de intrare pentru utilizatori. Un Service `type: LoadBalancer` sau LB-ul din fața ingress controller-ului.',
        detail='în cloud îl creează cloud-controller-manager · on-prem se folosește de obicei MetalLB · fără el rămâne NodePort (30000–32767)',
        exam='`kubectl expose ... --type=NodePort` e varianta rapidă de la examen, pentru că într-un cluster local nu există LB.'),
    'users': dict(name='Utilizatori', kind='client', color='--muted',
        role='Clienții aplicației. Ajung în cluster prin load balancer-ul aplicațiilor, nu prin cel al API-ului.',
        detail='două căi separate: administratorii pe `:6443`, utilizatorii pe `:443`',
        exam='Cele două load balancere au roluri diferite și nu se confundă.'),
    'registry': dict(name='Registry de imagini', kind='extern', color='--muted',
        role='De aici trag kubelet și containerd imaginile, pe fiecare nod, când pornește un pod.',
        detail='registry public sau privat · pentru unul privat, Secret de tip `docker-registry` și `imagePullSecrets`',
        exam='`ErrImagePull` și `ImagePullBackOff`: verifică numele, tag-ul și credențialele.'),
    'storage': dict(name='Storage (CSI)', kind='date', color='--data-s',
        role='Stocare persistentă prin driver CSI. Un StorageClass creează PV-uri dinamic, iar PVC-ul podului se leagă de un PV.',
        detail='`StorageClass` · `PersistentVolume` · `PersistentVolumeClaim` · modul `WaitForFirstConsumer` așteaptă să se știe nodul',
        exam='PVC rămas Pending: verifică `storageClassName`, `accessModes`, capacitatea și modul de binding.'),
    'cni': dict(name='Rețeaua de poduri', kind='rețea', color='--net-s',
        role='O rețea plată: orice pod ajunge la orice alt pod, pe orice nod, fără NAT. CNI-ul o construiește peste rețeaua nodurilor.',
        detail='pod CIDR (aici `192.168.0.0/16`) separat de Service CIDR (`10.96.0.0/12`) și de rețeaua nodurilor',
        exam='Cele trei rețele trebuie să nu se suprapună. La `kubeadm init` pod CIDR se dă cu `--pod-network-cidr`.'),
}

html2 = '''<title>Cluster Kubernetes tipic</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&family=Space+Grotesk:wght@500;700&display=swap">
<style>''' + css1 + '''
.c rect { pointer-events: all; }
.strip { fill: var(--card); }
</style>

<div class="wrap">
  <header>
    <h1>Cluster Kubernetes tipic</h1>
    <p class="lead">Un cluster de producție cu control plane în înaltă disponibilitate. Apasă pe o componentă ca să vezi ce face, ce trebuie să știi despre ea și ce poți fi întrebat la examen.</p>
  </header>
  <div class="main">
    <figure>
      <div class="fig">
        <svg id="svg" viewBox="0 0 1090 724" role="group" aria-label="''' + cap2 + '''">__SVG__</svg>
      </div>
      <figcaption>Căile sunt separate. Administratorii ajung la apiserver prin load balancer-ul API, iar utilizatorii ajung la aplicații prin load balancer-ul aplicațiilor și ingress controller. Kubelet-urile și kube-proxy tot prin load balancer-ul API vorbesc cu planul de control.</figcaption>
    </figure>
    <aside class="panel" id="panel" aria-live="polite"></aside>
  </div>
</div>
<script>
const ESC = s => s.replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
const fmt = s => ESC(s).replace(/`([^`]+)`/g, '<code>$1</code>');
const K = __K__;
const panel = document.getElementById('panel');
function show(k) {
  const d = K[k];
  panel.innerHTML = `<h2>${ESC(d.name)}</h2>
    <p class="kind" style="color:var(${d.color})">${ESC(d.kind)}</p>
    <p class="role">${fmt(d.role)}</p>
    <dl>
      <div><dt>Detalii</dt><dd>${fmt(d.detail)}</dd></div>
      <div><dt>La examen</dt><dd>${fmt(d.exam)}</dd></div>
    </dl>`;
}
const comps = [...document.querySelectorAll('.c')];
function select(el) {
  comps.forEach(c => c.classList.remove('sel'));
  el.classList.add('sel');
  show(el.dataset.k);
}
comps.forEach(el => {
  el.addEventListener('click', () => select(el));
  el.addEventListener('keydown', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); select(el); } });
});
select(document.querySelector('[data-k="apiserver"]'));
</script>
'''
html2 = html2.replace('__SVG__', inner2).replace('__K__', json.dumps(K, ensure_ascii=False))
(OUT / 'cluster-tipic.html').write_text(html2)
print('ok', {f.name: f.stat().st_size for f in OUT.iterdir()})
