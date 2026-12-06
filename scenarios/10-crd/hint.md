Indiciu: după ce instalezi CRD-ul, `k explain backup.spec` îți arată câmpurile ca la orice resursă nativă.
Pentru listă: `k get crd` + filtrare pe grup (`grep`, sau `-o jsonpath`/`custom-columns` cu `.spec.group`).
Fișierul trebuie să conțină doar numele, fără header.
