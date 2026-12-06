#!/usr/bin/env bash
# Rulează ca root în fiecare VM: pregătește nodul pentru kubeadm (ca pe nodurile de examen).
# Instalează Kubernetes v${K8S_MINOR} (implicit 1.34), ca să existe ce actualiza la 1.35.
set -euo pipefail
K8S_MINOR="${K8S_MINOR:-1.34}"
export DEBIAN_FRONTEND=noninteractive

# kernel + sysctl
cat >/etc/modules-load.d/k8s.conf <<EOF
overlay
br_netfilter
EOF
modprobe overlay; modprobe br_netfilter
cat >/etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system >/dev/null
swapoff -a; sed -i '/ swap / s/^/#/' /etc/fstab

# containerd
apt-get update -qq
apt-get install -y -qq containerd apt-transport-https ca-certificates curl gpg vim bash-completion jq >/dev/null
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl restart containerd; systemctl enable containerd >/dev/null 2>&1

# repo Kubernetes v1.34 (pkgs.k8s.io)
mkdir -p /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/Release.key" | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/ /" \
  >/etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
V=$(apt-cache madison kubeadm | awk '{print $3}' | sort -V | tail -1)   # ultima versiune din repo-ul ales
apt-get install -y -qq --allow-downgrades --allow-change-held-packages \
  kubelet="$V" kubeadm="$V" kubectl="$V" cri-tools >/dev/null
apt-mark hold kubelet kubeadm kubectl >/dev/null
systemctl enable kubelet >/dev/null 2>&1

# crictl → containerd
cat >/etc/crictl.yaml <<EOF
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
EOF

# kubelet să folosească IP-ul din rețeaua user-v2 (altfel alege interfața NAT)
IP=$(ip -4 -o addr show | awk '$4 ~ /^192\.168\.104\./ {split($4,a,"/"); print a[1]; exit}')
[ -n "$IP" ] && echo "KUBELET_EXTRA_ARGS=--node-ip=$IP" >/etc/default/kubelet

echo 'source <(kubectl completion bash); alias k=kubectl; complete -o default -F __start_kubectl k' >/root/.bash_aliases
echo "provision ok: $(hostname) $IP kubeadm $(kubeadm version -o short)"
