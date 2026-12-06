Indiciu: `ip -4 addr` pe cka-cp pentru adresa 192.168.104.x → `kubeadm init --apiserver-advertise-address=... --pod-network-cidr=...`.
La final kubeadm îți afișează exact comenzile pentru kubeconfig și `kubeadm join ...` — copiază-le.
Ai pierdut comanda de join? `kubeadm token create --print-join-command`.
