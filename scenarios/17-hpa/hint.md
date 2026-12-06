Indiciu: `k autoscale deploy web --min 2 --max 6 --cpu-percent 50 $do > hpa.yaml`, apoi adaugi `spec.behavior`
(`k explain hpa.spec.behavior.scaleDown`). Metricile vin de la metrics-server: `k top pods -n autoscale`.
