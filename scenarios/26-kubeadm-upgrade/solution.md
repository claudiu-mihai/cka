# Soluție: kubeadm upgrade 1.34 → 1.35

## Control plane
```bash
cka ssh cka-cp
sed -i 's/v1.34/v1.35/' /etc/apt/sources.list.d/kubernetes.list
apt-get update
apt-cache madison kubeadm | head -3         # ex: 1.35.8-1.1
V=1.35.8-1.1                                  # ← pune versiunea găsită

apt-mark unhold kubeadm && apt-get install -y kubeadm=$V && apt-mark hold kubeadm
kubeadm version
kubeadm upgrade plan                          # arată ținta și ce componente se schimbă
kubeadm upgrade apply v1.35.8                 # y → ~2-4 min (static pods + CoreDNS + kube-proxy)

kubectl drain cka-cp --ignore-daemonsets
apt-mark unhold kubelet kubectl && apt-get install -y kubelet=$V kubectl=$V && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
kubectl uncordon cka-cp
kubectl get nodes                             # cka-cp v1.35.8
```

## Worker
```bash
# pe cka-cp:
kubectl drain cka-w1 --ignore-daemonsets      # (poate fi făcut și după upgrade-ul kubeadm pe worker)

cka ssh cka-w1
sed -i 's/v1.34/v1.35/' /etc/apt/sources.list.d/kubernetes.list
apt-get update
apt-mark unhold kubeadm && apt-get install -y kubeadm=$V && apt-mark hold kubeadm
kubeadm upgrade node                          # actualizează config-ul kubelet local
apt-mark unhold kubelet kubectl && apt-get install -y kubelet=$V kubectl=$V && apt-mark hold kubelet kubectl
systemctl daemon-reload && systemctl restart kubelet
exit

# pe cka-cp:
kubectl uncordon cka-w1
kubectl get nodes
```

**De reținut:**
- Upgrade **doar câte o versiune minoră** (1.34 → 1.35). Nu poți sări 1.33 → 1.35.
- `upgrade apply` doar pe **primul** control plane; pe celelalte control planes și pe workeri: `upgrade node`.
- kubelet poate fi cu până la 3 minore în urma apiserver-ului, niciodată înainte → mai întâi control plane.
- `apt-mark hold` previne upgrade-uri accidentale cu `apt upgrade`. Dacă uiți `unhold`: „held packages were changed”.
- Pe examen, repo-ul pentru versiunea țintă poate fi deja configurat — verifică cu `apt-cache madison kubeadm`.
- Ordinea de memorat: **kubeadm → upgrade → drain → kubelet/kubectl → restart → uncordon**.
