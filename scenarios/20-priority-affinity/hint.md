Indiciu: `k create priorityclass critical-batch --value=1000000`. Pentru affinity nu există comandă imperativă:
generează deployment-ul cu `$do` și copiază blocul `affinity` din docs („Assigning Pods to Nodes”).
Anti-affinity-ul selectează propriile poduri: `labelSelector: matchLabels: app: batch`.
