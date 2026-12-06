#!/usr/bin/env bash
# Creează clusterul kind "cka" (1 control-plane + 2 workeri, v1.35) cu add-on-urile necesare examenului.
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/env.sh"

CALICO_VERSION=v3.33.1
METRICS_VERSION=v0.9.1
GATEWAY_API_VERSION=v1.7.0
NODES=(cka-control-plane cka-worker cka-worker2)

say() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

say "Mașina podman 'cka'"
if ! podman machine inspect cka --format '{{.State}}' 2>/dev/null | grep -q running; then
  podman machine start cka
fi

if kind get clusters 2>/dev/null | grep -qx cka; then
  say "Clusterul 'cka' există deja"
else
  say "Creez clusterul kind ($K8S_VERSION)"
  kind create cluster --config "$LAB_DIR/cluster/kind.yaml" --kubeconfig "$KUBECONFIG" --wait 0s
fi
kubectl config rename-context kind-cka kind-cka >/dev/null 2>&1 || true

say "Calico $CALICO_VERSION (CNI cu NetworkPolicy)"
kubectl apply -f "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml" >/dev/null
kubectl wait --for=condition=Ready nodes --all --timeout=300s

say "metrics-server $METRICS_VERSION (kubectl top, HPA)"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_VERSION/components.yaml" >/dev/null
kubectl -n kube-system patch deploy metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null 2>&1 || true

say "Gateway API $GATEWAY_API_VERSION CRDs"
kubectl apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$GATEWAY_API_VERSION/standard-install.yaml" >/dev/null

say "Unelte pe noduri (vim, less, etcdctl/etcdutl $ETCD_VERSION pe control-plane)"
for n in "${NODES[@]}"; do
  podman exec "$n" bash -c 'command -v vim >/dev/null || (apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq vim less procps >/dev/null)' &
done
wait
podman exec cka-control-plane bash -c "
  set -e
  command -v etcdctl >/dev/null && exit 0
  arch=\$(uname -m); [ \"\$arch\" = aarch64 ] && arch=arm64 || arch=amd64
  curl -fsSL https://github.com/etcd-io/etcd/releases/download/$ETCD_VERSION/etcd-$ETCD_VERSION-linux-\$arch.tar.gz \
    | tar xz -C /usr/local/bin --strip-components=1 etcd-$ETCD_VERSION-linux-\$arch/etcdctl etcd-$ETCD_VERSION-linux-\$arch/etcdutl
"
# stare de referință pentru reset-uri (scenariile care strică nodurile restaurează de aici)
for n in "${NODES[@]}"; do
  podman exec "$n" bash -c 'mkdir -p /opt/cka-baseline && cp -an /etc/kubernetes /var/lib/kubelet/config.yaml /opt/cka-baseline/ 2>/dev/null; cp -an /usr/lib/systemd/system/kubelet.service.d /opt/cka-baseline/ 2>/dev/null || true'
done

kubectl -n kube-system rollout status deploy/metrics-server --timeout=180s >/dev/null || true
say "Gata"
kubectl get nodes -o wide
echo
echo "Următorul pas:  source env.sh && cka list"
