# Horizontal Pod Autoscaler
> Domain: Workloads & Scheduling · Weight: 5% · ~6 min

In namespace `autoscale`, the deployment `web` runs with a CPU request of `100m`.

1. Create a HorizontalPodAutoscaler named `web` (API `autoscaling/v2`) that scales deployment `web`
   between **2** and **6** replicas, targeting **50%** average CPU utilization.
2. To avoid flapping, scale-down must wait **30 seconds** of stabilization.
3. Make sure the HPA can read metrics (its `TARGETS` must not show `<unknown>`).
