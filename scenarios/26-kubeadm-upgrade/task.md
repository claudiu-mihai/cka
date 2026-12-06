# Upgrade the cluster with kubeadm
> Domain: Cluster Architecture · Weight: 8% · ~20 min · Cluster: cka-vm

The kubeadm cluster on `cka-cp` (control plane) and `cka-w1` (worker) runs Kubernetes **v1.34**.
Access the nodes with `cka ssh cka-cp` / `cka ssh cka-w1` (you are root).

1. Upgrade the control plane node `cka-cp` to the **latest v1.35 patch** (kubeadm, control plane components,
   kubelet and kubectl).
2. Upgrade the worker `cka-w1` to the same version.
3. Drain each node before upgrading its kubelet and make it schedulable again afterwards.
4. Do not upgrade etcd separately and do not upgrade the CNI.

The packages come from `pkgs.k8s.io`; the APT repository is currently configured for v1.34.
