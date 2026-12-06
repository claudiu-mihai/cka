Indiciu: podurile unui Deployment le creează ReplicaSet-ul — erorile apar acolo: `k -n team-a describe rs`.
O cotă pe `requests.cpu`/`limits.memory` obligă fiecare pod să le declare. Podurile vechi nu se recreează singure
imediat după ce adaugi LimitRange-ul (controllerul reîncearcă cu backoff) — `rollout restart` grăbește lucrurile.
