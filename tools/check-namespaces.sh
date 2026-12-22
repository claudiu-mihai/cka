#!/usr/bin/env bash
# Verifică dacă două scenarii folosesc același namespace.
# Resetul unui scenariu șterge namespace-ul, deci l-ar strica pe celălalt (în `cka start` sau în mock exam).
# Rulare: tools/check-namespaces.sh   (exit 1 dacă găsește coliziuni)
set -uo pipefail
cd "$(dirname "$0")/../scenarios" || exit 2
shared='^(default|kube-system|kube-public|kube-node-lease|local-path-storage)$'
list=$(for d in */; do
  id=${d%/}
  cat "$d"setup.sh "$d"reset.sh 2>/dev/null \
    | grep -oE '((create|delete) (ns|namespace) +|namespace: *|(^| )-n +|--namespace[= ])[a-z0-9][a-z0-9-]*' \
    | awk '{print $NF}' | sed 's/^--namespace=//' | grep -vE "$shared" | sort -u \
    | sed "s|^|$id |"
done)
dups=$(echo "$list" | awk '{print $2}' | sort | uniq -d)
if [ -z "$dups" ]; then
  echo "OK: fiecare namespace aparține unui singur scenariu ($(echo "$list" | awk '{print $2}' | sort -u | wc -l | tr -d ' ') namespace-uri)."
  exit 0
fi
echo "Coliziuni de namespace:"
for ns in $dups; do echo "  $ns: $(echo "$list" | awk -v n="$ns" '$2==n{print $1}' | tr '\n' ' ')"; done
exit 1
