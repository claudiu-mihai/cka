# New Services are unreachable
> Domain: Troubleshooting · Weight: 8% · ~12 min

In namespace `edge` there is a Deployment `echo` (2 replicas, Ready) and a ClusterIP Service `echo`
on port 80. The Service has endpoints, but connections to it from inside the cluster time out.
Older Services in the cluster still seem to work.

1. Find the root cause and fix it, so that `http://echo.edge` is reachable from any pod.
2. Do not modify the Deployment or the Service `echo`.
3. Write the name of the broken component and the root cause (one line) to
   `~/devbox/cka/work/30-new-services-unreachable/cause.txt`.
