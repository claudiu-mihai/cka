#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
H="-n autoscale hpa.v2.autoscaling web"
eq "HPA țintește deployment/web" "$(jp $H '{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}')" "Deployment/web"
eq "min 2 / max 6"               "$(jp $H '{.spec.minReplicas}/{.spec.maxReplicas}')" "2/6"
eq "CPU averageUtilization 50"   "$(jp $H '{.spec.metrics[?(@.resource.name=="cpu")].resource.target.averageUtilization}')" "50"
eq "scaleDown stabilizationWindowSeconds 30" "$(jp $H '{.spec.behavior.scaleDown.stabilizationWindowSeconds}')" "30"
eq "HPA citește metrici (ScalingActive=True)" "$(jp $H '{.status.conditions[?(@.type=="ScalingActive")].status}')" "True"
crit "deployment-ul are ≥2 replici" test "$(jp -n autoscale deploy web '{.status.readyReplicas}')" -ge 2
summary
