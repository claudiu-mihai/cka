# Soluție: kubelet cu binar greșit și kubeconfig greșit

```bash
k get nodes                                   # cka-worker NotReady
cka ssh cka-worker
systemctl status kubelet
#   activating (auto-restart) … status=203/EXEC   ← systemd nu poate executa binarul
systemctl cat kubelet | grep ExecStart        # /usr/local/bin/kubelet
which kubelet                                 # /usr/bin/kubelet
vim /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
#   ExecStart=/usr/bin/kubelet $KUBELET_KUBECONFIG_ARGS …
systemctl daemon-reload                       # OBLIGATORIU după modificarea unit-urilor
systemctl restart kubelet

journalctl -u kubelet -n 20 --no-pager
#   dial tcp …:6334: connect: connection refused   ← greșeala 2
grep -- --kubeconfig /etc/systemd/system/kubelet.service.d/10-kubeadm.conf   # /etc/kubernetes/kubelet.conf
vim /etc/kubernetes/kubelet.conf              # server: https://cka-control-plane:6443
systemctl restart kubelet
systemctl is-enabled kubelet                  # enabled (altfel: systemctl enable kubelet)
exit
k get nodes -w                                # Ready în ~20s
```

**De ce:** kubelet e un serviciu systemd, nu un pod. Fișierele de reținut:

| Fișier | Ce conține |
|---|---|
| `/usr/lib/systemd/system/kubelet.service` (sau `/lib/…`) | unit-ul de bază |
| `/etc/systemd/system/kubelet.service.d/10-kubeadm.conf` (pe Ubuntu cu pachete: `/usr/lib/systemd/system/kubelet.service.d/`) | `ExecStart`, flagurile `--kubeconfig`, `--config` |
| `/etc/kubernetes/kubelet.conf` | cum ajunge kubelet la API server (server, certificat client) |
| `/var/lib/kubelet/config.yaml` | KubeletConfiguration: clientCAFile, cgroupDriver, staticPodPath, clusterDNS |
| `/var/lib/kubelet/kubeadm-flags.env` | flaguri adăugate de kubeadm (ex. container runtime endpoint) |

**Coduri systemd utile:** `203/EXEC` înseamnă binar lipsă sau neexecutabil. `1/FAILURE` înseamnă că kubelet a pornit și a murit,
deci cauza e în journal.

**Capcană:** după ce editezi un fișier de unit sau un drop-in, `systemctl restart` fără `daemon-reload` folosește
în continuare vechea definiție. systemd te avertizează în `systemctl status`.
