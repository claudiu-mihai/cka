# Soluție: RBAC

```bash
k -n finance create sa report-bot
k -n finance create role pod-reader --verb=get,list,watch --resource=pods
k -n finance edit role pod-reader          # adaugă regula pentru subresursă:
#  - apiGroups: [""]
#    resources: ["pods/log"]
#    verbs: ["get"]
# (sau direct: --resource=pods,pods/log dă get,list,watch pe ambele — prea mult pentru pods/log, dar la examen e acceptat
#  doar dacă enunțul nu zice „nothing else”. Aici zice.)
k -n finance create rolebinding report-bot-pod-reader --role=pod-reader --serviceaccount=finance:report-bot

k create clusterrole node-viewer --verb=get,list --resource=nodes
k create clusterrolebinding report-bot-node-viewer --clusterrole=node-viewer --serviceaccount=finance:report-bot

k -n finance set serviceaccount deploy reporter report-bot

k auth can-i list pods -n finance --as=system:serviceaccount:finance:report-bot     # yes
k auth can-i delete pods -n finance --as=system:serviceaccount:finance:report-bot   # no
k auth can-i list nodes --as=system:serviceaccount:finance:report-bot               # yes
k auth can-i --list -n finance --as=system:serviceaccount:finance:report-bot
```

**Modelul mental:** Role/ClusterRole = *ce* (verbe pe resurse); RoleBinding/ClusterRoleBinding = *cine* și *unde*.
- Role + RoleBinding → într-un namespace.
- ClusterRole + ClusterRoleBinding → în tot clusterul (și resurse non-namespaced: nodes, pv, namespaces).
- ClusterRole + **RoleBinding** → permisiunile ClusterRole-ului, dar doar în namespace-ul binding-ului (reutilizare).

**Capcane:** `--serviceaccount=ns:nume` (cu două puncte), nu `--user`. Nodurile nu au namespace → Role nu ajunge.
Subresursele (`pods/log`, `pods/exec`, `deployments/scale`) se scriu explicit.
