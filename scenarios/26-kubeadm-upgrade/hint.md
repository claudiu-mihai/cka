Indiciu: întâi schimbi repo-ul în `/etc/apt/sources.list.d/kubernetes.list` (v1.34 → v1.35) pe **ambele** noduri.
Ordinea pe control plane: kubeadm → `kubeadm upgrade plan` → `kubeadm upgrade apply vX` → drain → kubelet+kubectl → restart → uncordon.
Pe worker: kubeadm → `kubeadm upgrade node` → drain (de pe cp) → kubelet+kubectl → restart → uncordon.
Documentația: „Upgrading kubeadm clusters” pe kubernetes.io.
