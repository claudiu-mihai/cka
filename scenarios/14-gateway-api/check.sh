#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
GW="-n gw gateway web-gateway"; RT="-n gw httproute web-route"
eq "Gateway: gatewayClassName" "$(jp $GW '{.spec.gatewayClassName}')" "cka-gateway-class"
eq "Gateway: listener http / HTTP / 80 / shop.cka.local" \
   "$(jp $GW '{.spec.listeners[0].name}/{.spec.listeners[0].protocol}/{.spec.listeners[0].port}/{.spec.listeners[0].hostname}')" \
   "http/HTTP/80/shop.cka.local"
eq "HTTPRoute: parentRef → web-gateway" "$(jp $RT '{.spec.parentRefs[0].name}')" "web-gateway"
eq "HTTPRoute: hostname shop.cka.local" "$(jp $RT '{.spec.hostnames[0]}')" "shop.cka.local"
rules=$(kubectl get $RT -o json 2>/dev/null | jq -r '[.spec.rules[] | (.matches // [{"path":{"type":"PathPrefix","value":"/"}}])[] as $m
        | "\($m.path.type):\($m.path.value)->\(.backendRefs[0].name):\(.backendRefs[0].port)"] | sort | join(",")' 2>/dev/null)
eq "HTTPRoute: /api → shop-api:8080 și / → shop-web:80 (PathPrefix)" "$rules" "PathPrefix:/->shop-web:80,PathPrefix:/api->shop-api:8080"
crit "Ingress web-ingress a fost șters" bash -c '! kubectl -n gw get ingress web-ingress'
summary
