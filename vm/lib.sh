# Helpers pentru scenariile pe VM (sourced).
vmsh()   { limactl shell "$1" sudo bash -c "$2"; }               # rulează ca root în VM
vmk()    { limactl shell cka-cp sudo kubectl --kubeconfig /etc/kubernetes/admin.conf "$@"; }
vm_ip()  { limactl shell "$1" ip -4 -o addr show | awk '$4 ~ /^192\.168\.104\./ {split($4,a,"/"); print a[1]; exit}'; }

# kubeadm reset complet pe ambele noduri + reinstalare pachete v1.34
vm_wipe() {
  for vm in cka-cp cka-w1; do
    vmsh "$vm" '
      kubeadm reset -f >/dev/null 2>&1 || true
      rm -rf /etc/cni/net.d /var/lib/etcd /root/.kube /etc/kubernetes/*.conf /etc/kubernetes/manifests/* /opt/cka
      iptables -F; iptables -t nat -F; iptables -X 2>/dev/null; true
    '
    limactl shell "$vm" sudo env K8S_MINOR=1.34 bash -s <"$LAB_DIR/vm/provision.sh" >/dev/null
  done
}

# kubeadm init + Calico + join (folosit ca setup pentru scenariul de upgrade)
vm_bootstrap() {
  local ip; ip=$(vm_ip cka-cp)
  vmsh cka-cp "kubeadm init --apiserver-advertise-address=$ip --pod-network-cidr=192.168.0.0/16 >/var/log/kubeadm-init.log 2>&1"
  vmsh cka-cp 'mkdir -p /root/.kube && cp /etc/kubernetes/admin.conf /root/.kube/config'
  vmk apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml >/dev/null
  local join; join=$(vmsh cka-cp 'kubeadm token create --print-join-command')
  vmsh cka-w1 "$join >/var/log/kubeadm-join.log 2>&1"
  vmk wait --for=condition=Ready nodes --all --timeout=300s
  vm_kubeconfig
}

# adaugă/actualizează contextul "cka-vm" în kubeconfig-ul de laborator (lima expune 6443 pe 127.0.0.1)
vm_kubeconfig() {
  local tmp; tmp=$(mktemp)
  limactl shell cka-cp sudo cat /etc/kubernetes/admin.conf >"$tmp" || { rm -f "$tmp"; return 1; }
  local ca crt key
  ca=$(KUBECONFIG="$tmp" kubectl config view --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')
  crt=$(KUBECONFIG="$tmp" kubectl config view --raw -o jsonpath='{.users[0].user.client-certificate-data}')
  key=$(KUBECONFIG="$tmp" kubectl config view --raw -o jsonpath='{.users[0].user.client-key-data}')
  rm -f "$tmp"
  local d; d=$(mktemp -d)
  echo "$ca" | base64 -d >"$d/ca"; echo "$crt" | base64 -d >"$d/crt"; echo "$key" | base64 -d >"$d/key"
  kubectl config set-cluster cka-vm --server=https://127.0.0.1:6443 --tls-server-name=kubernetes \
    --certificate-authority="$d/ca" --embed-certs >/dev/null
  kubectl config set-credentials cka-vm-admin --client-certificate="$d/crt" --client-key="$d/key" --embed-certs >/dev/null
  kubectl config set-context cka-vm --cluster=cka-vm --user=cka-vm-admin >/dev/null
  kubectl config use-context kind-cka >/dev/null 2>&1
  rm -rf "$d"
}
