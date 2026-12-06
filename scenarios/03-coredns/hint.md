Indiciu: `k -n kube-system get pods -l k8s-app=kube-dns` și `describe` pe un pod care nu pornește.
Apoi uită-te atent în ConfigMap-ul `coredns`: zona servită trebuie să fie exact domeniul clusterului.
