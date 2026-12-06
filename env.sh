# source env.sh  — mediul laboratorului CKA (kubeconfig izolat + mașina podman "cka")
export LAB_DIR="${LAB_DIR:-$HOME/devbox/cka}"
export KUBECONFIG="$LAB_DIR/.kube/config"
export KIND_EXPERIMENTAL_PROVIDER=podman
export CONTAINER_CONNECTION=cka-root
export K8S_VERSION=v1.35.8
export ETCD_VERSION=v3.6.6
export PATH="$LAB_DIR:$PATH"
# ca la examen
alias k=kubectl 2>/dev/null || true
export do="--dry-run=client -o yaml"
export now="--force --grace-period 0"
case $- in *i*) ;; *) return 0 2>/dev/null || true ;; esac
if [ -n "${ZSH_VERSION:-}" ]; then
  autoload -Uz compinit 2>/dev/null && compinit -i 2>/dev/null
  source <(kubectl completion zsh) 2>/dev/null && compdef k=kubectl 2>/dev/null
elif [ -n "${BASH_VERSION:-}" ]; then
  source <(kubectl completion bash) 2>/dev/null && complete -o default -F __start_kubectl k
fi
