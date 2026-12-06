Indiciu: fără API server nu ai `kubectl logs`. Pe nod ai `crictl ps -a | grep apiserver` și `crictl logs <id>`,
sau direct `/var/log/pods/kube-system_kube-apiserver-*/`. Sunt **două** greșeli în manifest.
