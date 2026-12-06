Indiciu: un PVC se leagă de un PV doar dacă se potrivesc **storageClassName**, **accessModes** și capacitatea (PV ≥ cerere).
`k describe pvc old-claim` și compară cu `k get pv pv-legacy -o yaml`. Majoritatea câmpurilor din spec-ul unui PVC
sunt imutabile → îl recreezi.
