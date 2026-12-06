#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
eps=$(kubectl -n blog get endpointslices -l kubernetes.io/service-name=frontend-svc \
      -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' 2>/dev/null | grep -c .)
eq  "frontend-svc are 2 endpoints" "$eps" "2"
has "http://frontend-svc.blog răspunde cu pagina nginx" "$(netprobe blog 'wget -qO- -T 5 http://frontend-svc.blog:80')" "Welcome to nginx"
eq  "Deployment-ul nemodificat (generation 1)" "$(jp -n blog deploy frontend '{.metadata.generation}')" "1"
summary
