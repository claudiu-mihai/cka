# Soluție: Service fără endpoints

```bash
k -n blog get svc frontend-svc -o wide          # SELECTOR app=front-end,tier=web
k -n blog get pods --show-labels                # app=frontend,tier=web
k -n blog get endpointslices                    # <unset>  → selector greșit
k -n blog edit svc frontend-svc
#   selector: app: frontend
#   targetPort: 80          (sau numele portului: http)
k -n blog get ep frontend-svc                   # 2 IP-uri :80
k -n blog run t --rm -it --image=busybox:1.37 --restart=Never -- wget -qO- frontend-svc
```

**De ce:** Service = selector + porturi. EndpointSlice controller-ul pune în slice IP-urile podurilor **Ready**
care au *toate* label-urile din selector. `port` = portul serviciului; `targetPort` = portul din container.

**Ordinea de diagnostic pentru „service nu merge”:**
1. are endpoints? (nu → selector / pod nu e Ready din cauza readinessProbe)
2. targetPort corect? (`k get pod -o yaml | grep containerPort`)
3. curl direct pe IP-ul podului (ocolește serviciul)
4. NetworkPolicy care blochează? DNS?

**Tip:** `targetPort: http` (port numit) e robust: dacă se schimbă numărul portului în pod, serviciul rămâne valid.
