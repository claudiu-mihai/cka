Indiciu: default deny = `podSelector: {}` + `policyTypes: [Ingress]` fără reguli `ingress`.
În `from:`, un singur element cu `podSelector` + `namespaceSelector` = AND; două elemente separate (`- podSelector`,
`- namespaceSelector`) = OR. Aici ai nevoie de OR.
