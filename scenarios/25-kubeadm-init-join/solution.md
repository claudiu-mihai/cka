# Soluție: kubeadm init + join

```bash
cka ssh cka-cp
ip -4 -o addr | grep 192.168.104          # ex: 192.168.104.3
kubeadm init --apiserver-advertise-address=192.168.104.3 --pod-network-cidr=192.168.0.0/16
#   ... la final:
mkdir -p $HOME/.kube
cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config

kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml
kubeadm token create --print-join-command  # copiază linia
exit

cka ssh cka-w1
kubeadm join 192.168.104.3:6443 --token ... --discovery-token-ca-cert-hash sha256:...
exit

cka ssh cka-cp
kubectl get nodes -w                       # ambele Ready după ~1 min (după ce pornește Calico)
```

**Ce face `kubeadm init` (fazele):** preflight → certs (`/etc/kubernetes/pki`) → kubeconfig-uri → static pod manifests
(etcd, apiserver, controller-manager, scheduler) → așteaptă kubelet → upload config → mark control-plane (taint)
→ bootstrap token → addons (CoreDNS, kube-proxy).

**De reținut:**
- Nodurile rămân `NotReady` până instalezi **CNI-ul** — CoreDNS stă Pending. Normal.
- `--pod-network-cidr` trebuie să corespundă cu CNI-ul (Calico implicit 192.168.0.0/16).
- Preflight eșuează dacă: swap activ, `ip_forward=0`, containerd oprit, port 6443 ocupat → citește mesajul.
- Token-ul expiră după 24h. `kubeadm token list`.
- `kubeadm reset -f` anulează init/join pe un nod (plus curățat `/etc/cni/net.d` și iptables).
