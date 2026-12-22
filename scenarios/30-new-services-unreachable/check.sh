#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
has  "config.conf indică kubeconfig-ul montat (/var/lib/kube-proxy/kubeconfig.conf)" \
     "$(kubectl -n kube-system get cm kube-proxy -o jsonpath='{.data.config\.conf}' 2>/dev/null)" "kubeconfig: /var/lib/kube-proxy/kubeconfig.conf"
want=$(jp -n kube-system ds kube-proxy '{.status.desiredNumberScheduled}')
eq   "toate podurile kube-proxy Ready" "$(jp -n kube-system ds kube-proxy '{.status.numberReady}')" "${want:-x}"
crit "niciun pod kube-proxy în CrashLoopBackOff" \
     bash -c "! kubectl -n kube-system get pods -l k8s-app=kube-proxy --no-headers | grep -qv ' Running '"
has  "http://echo.edge răspunde" "$(netprobe default 'wget -qO- -T 5 http://echo.edge')" "Welcome to nginx"
eq   "Service echo nemodificat (port 80)" "$(jp -n edge svc echo '{.spec.ports[0].port}')" "80"
eq   "Deployment echo nemodificat (generation 1)" "$(jp -n edge deploy echo '{.metadata.generation}')" "1"
f="$LAB_DIR/work/30-new-services-unreachable/cause.txt"
crit "cause.txt numește kube-proxy" grep -qi 'kube-proxy' "$f"
summary
