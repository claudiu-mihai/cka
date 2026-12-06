Indiciu: „bad address” e o eroare de **rezolvare de nume**, nu de conectare. Încearcă din podul `api`
`wget -T3 <ClusterIP-ul lui db>`: dacă merge pe IP, problema e DNS. Unde rulează serverul DNS al clusterului,
pe ce port și protocol, și permite vreo politică egress acolo?
