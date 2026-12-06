# Helpers pentru scenarii. Folosire în check.sh:  source "$LAB_DIR/lib/check.sh"
# check.sh e STRICT read-only.
P=0; T=0

ok()   { P=$((P+1)); T=$((T+1)); echo "  ${G:-}✔${N:-} $1"; }
ko()   { T=$((T+1)); echo "  ${R:-}✘${N:-} $1"; [ -n "${2:-}" ] && echo "      ${D:-}→ $2${N:-}"; return 0; }

# crit "descriere" <comandă...>   — trece dacă comanda iese cu 0
crit() { local d="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$d"; else ko "$d"; fi; }

# eq "descriere" "<valoare obținută>" "<valoare așteptată>"
eq() { if [ "$2" = "$3" ]; then ok "$1"; else ko "$1" "așteptat '$3', găsit '${2:-<gol>}'"; fi; }

# has "descriere" "<text>" "<subșir>"
has() { case "$2" in *"$3"*) ok "$1";; *) ko "$1" "lipsește '$3'";; esac; }

# jp <resursă> <nume> [-n ns] <jsonpath>   — valoare sau gol
jp() { local path="${@: -1}"; kubectl get "${@:1:$#-1}" -o jsonpath="$path" 2>/dev/null; }

exists() { kubectl get "$@" >/dev/null 2>&1; }

# onnode <nod> <comandă shell>   — rulează pe nod (read-only în check!)
onnode() { podman exec "$1" bash -c "$2" 2>/dev/null; }

# pod efemer pentru teste de rețea: netprobe <ns> <comandă> [labels]
netprobe() {
  local ns="$1" cmd="$2" labels="${3:-run=cka-probe}"
  kubectl -n "$ns" run "cka-probe-$RANDOM" --rm -i --restart=Never --quiet --labels="$labels" \
    --image=busybox:1.37 --command -- sh -c "$cmd" 2>/dev/null
}

summary() {
  echo "__SCORE__ $P $T"
  echo "  ${D:-}$P/$T criterii${N:-}"
  [ "$P" -eq "$T" ]
}
