# Expose an application: NodePort and Ingress
> Domain: Services & Networking · Weight: 6% · ~8 min

In namespace `expose` the deployment `catalog` runs nginx on container port 80 (port name `http`).

1. Expose `catalog` with a Service `catalog-np` of type **NodePort** on port `80`, node port `30081`.
2. Create a ClusterIP Service `catalog` on port `8080` targeting the container port `http`.
3. Create an Ingress `catalog-ingress` with IngressClass `nginx` that routes
   `http://catalog.cka.local/catalog` (prefix) to Service `catalog` port `8080`.
4. Verify from inside the cluster that `http://<any node InternalIP>:30081` returns the nginx page.
