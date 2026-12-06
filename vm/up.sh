#!/usr/bin/env bash
# Creează 2 VM-uri Ubuntu (lima, vz): cka-cp (control plane) și cka-w1 (worker), pregătite pentru kubeadm v1.34.
# Clusterul NU e inițializat — asta e treaba ta în scenariul 25 (sau `vm/bootstrap.sh` pentru scenariul 26).
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
for vm in cka-cp cka-w1; do
  if limactl list -q 2>/dev/null | grep -qx "$vm"; then
    limactl list "$vm" --format '{{.Status}}' | grep -q Running || limactl start "$vm"
    continue
  fi
  echo "==> creez $vm"
  limactl create --name "$vm" --tty=false --vm-type vz --cpus 2 --memory 2 --disk 20 \
    --network lima:user-v2 template:ubuntu-24.04
  limactl start "$vm"
  limactl shell "$vm" sudo hostnamectl set-hostname "$vm"
  limactl shell "$vm" sudo bash -s <"$DIR/provision.sh"
done
echo
limactl list cka-cp cka-w1
echo
echo "Acces:  cka ssh cka-cp   |   cka ssh cka-w1"
