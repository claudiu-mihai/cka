# Bootstrap a cluster with kubeadm
> Domain: Cluster Architecture · Weight: 8% · ~15 min · Cluster: cka-vm

Two Ubuntu nodes are prepared: `cka-cp` and `cka-w1` (containerd, kubeadm, kubelet and kubectl installed).
Access them with `cka ssh cka-cp` / `cka ssh cka-w1` (you are root).

1. Initialize a Kubernetes control plane on `cka-cp` with kubeadm, using pod network CIDR `192.168.0.0/16`.
   The API server must advertise the node's `192.168.104.x` address.
2. Configure `kubectl` for `root` on `cka-cp`.
3. Install the Calico CNI:
   `kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml`
4. Join `cka-w1` to the cluster as a worker.
5. Both nodes must be `Ready`.
