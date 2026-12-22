Indiciu: `k -n blog get endpointslices` (sau `k get ep`) — dacă e gol, selectorul nu se potrivește cu label-urile
podurilor (`k get pods --show-labels`). Dacă are endpoints dar tot nu merge, compară `targetPort` cu portul containerului.
