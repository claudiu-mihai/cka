# Soluție: kube-scheduler stricat

```bash
k -n pending-app get pods -o wide            # Pending, NODE <none>
k -n pending-app describe pod -l app=web     # Events: <none>  ← nimeni nu încearcă să-l programeze
k -n kube-system get pods | grep sched # kube-scheduler-…  RunContainerError / CrashLoopBackOff
k -n kube-system describe pod kube-scheduler-cka-control-plane | grep -A2 -i message
#   exec: "kube-schedular": executable file not found in $PATH   ← greșeala 1

cka ssh cka-control-plane
cp /etc/kubernetes/manifests/kube-scheduler.yaml /root/       # backup ÎN AFARA directorului manifests
vim /etc/kubernetes/manifests/kube-scheduler.yaml
#   - kube-scheduler
crictl ps -a | grep sched; crictl logs <id>
#   stat /etc/kubernetes/kube-scheduler.conf: no such file     ← greșeala 2
ls /etc/kubernetes/*.conf                                     # scheduler.conf
#   --kubeconfig=/etc/kubernetes/scheduler.conf
watch crictl ps                                               # kube-scheduler Running
k -n pending-app get pods -o wide                                   # Running pe worker-e
```

**De ce:** schedulerul este cel care setează `spec.nodeName`. Când lipsește, podurile rămân Pending fără
niciun eveniment. Prin contrast, un `FailedScheduling` cu „0/3 nodes are available…” înseamnă că schedulerul
merge, dar nu găsește un nod potrivit (taints, resurse, affinity). Vezi scenariul 04.

Similar, dacă **controller-manager** nu merge, Deployment-ul nu primește ReplicaSet sau ReplicaSet-ul nu primește poduri
(vezi scenariul 29). Dacă **kubelet** nu merge, podul are nod atribuit, dar rămâne Pending/ContainerCreating.

| Simptom | Componenta |
|---|---|
| Pod Pending, NODE `<none>`, fără evenimente | kube-scheduler |
| Deployment fără RS / RS cu 0 poduri, fără evenimente | kube-controller-manager |
| Pod atribuit unui nod, nu pornește, nodul NotReady | kubelet |
| `kubectl` nu răspunde deloc | kube-apiserver / etcd |

**Capcană:** „executable not found” nu apare în `crictl logs`, pentru că containerul nu a pornit deloc.
Îl vezi în `describe pod` sau în `journalctl -u kubelet | grep -i scheduler`.
