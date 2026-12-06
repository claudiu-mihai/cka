#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eq  "catalog-np: NodePort 80 → 30081" "$(jp -n expose svc catalog-np '{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].nodePort}')" "NodePort:80:30081"
eq  "catalog: ClusterIP 8080 → http"  "$(jp -n expose svc catalog '{.spec.type}:{.spec.ports[0].port}:{.spec.ports[0].targetPort}')" "ClusterIP:8080:http"
NIP=$(jp node cka-worker '{.status.addresses[?(@.type=="InternalIP")].address}')
has "http://<node>:30081 răspunde" "$(netprobe expose "wget -qO- -T 5 http://$NIP:30081")" "Welcome to nginx"
has "http://catalog.expose:8080 răspunde" "$(netprobe expose 'wget -qO- -T 5 http://catalog.expose:8080')" "Welcome to nginx"
I="-n expose ingress catalog-ingress"
eq  "Ingress: ingressClassName nginx" "$(jp $I '{.spec.ingressClassName}')" "nginx"
eq  "Ingress: host catalog.cka.local" "$(jp $I '{.spec.rules[0].host}')" "catalog.cka.local"
eq  "Ingress: /catalog Prefix → catalog:8080" \
    "$(jp $I '{.spec.rules[0].http.paths[0].path}:{.spec.rules[0].http.paths[0].pathType}:{.spec.rules[0].http.paths[0].backend.service.name}:{.spec.rules[0].http.paths[0].backend.service.port.number}')" \
    "/catalog:Prefix:catalog:8080"
summary
