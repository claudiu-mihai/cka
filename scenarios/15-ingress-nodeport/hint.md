Indiciu: `k expose deploy` generează serviciul; pentru nodePort fix: `--dry-run=client -o yaml` și adaugi `nodePort`.
Ingress imperativ: `k create ingress <nume> --class=nginx --rule="host/path*=svc:port"` (`*` = Prefix).
