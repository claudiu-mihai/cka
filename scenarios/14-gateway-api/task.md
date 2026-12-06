# Migrate an Ingress to Gateway API
> Domain: Services & Networking · Weight: 6% · ~10 min

In namespace `gw`, the Ingress `web-ingress` routes traffic for host `shop.cka.local` to two services.
The team is migrating to Gateway API. A GatewayClass `cka-gateway-class` already exists.

1. Create a Gateway `web-gateway` in namespace `gw` that uses GatewayClass `cka-gateway-class`
   and has one HTTP listener named `http` on port `80` for hostname `shop.cka.local`.
2. Create an HTTPRoute `web-route` attached to `web-gateway` that reproduces the routing rules of
   `web-ingress` exactly (same host, same paths, same backends and ports).
3. Delete the Ingress `web-ingress` once the HTTPRoute exists.

(There is no Gateway controller in this lab, so the Gateway will not become `Programmed` — only the objects are checked.)
