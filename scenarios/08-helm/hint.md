Indiciu: `helm show values <chart>` pentru chei; `--set a.b=c` pentru valori imbricate.
La upgrade, `--reuse-values` (sau repeți `--set`-urile). Pentru rollback: `helm history` → `helm rollback <release> <rev>`.
