# Soluție: kubelet stricat pe worker

```bash
k get nodes                       # cka-worker2 NotReady
k describe node cka-worker2       # "Kubelet stopped posting node status" → problema e pe nod, nu în API
cka ssh cka-worker2               # examen: ssh cka-worker2 ; sudo -i

systemctl status kubelet          # inactive (dead), disabled  ← 2 probleme
systemctl start kubelet
journalctl -u kubelet -n 30 --no-pager
#  ... unable to load client CA file /etc/kubernetes/pki/ca-cert.crt: no such file
ls /etc/kubernetes/pki/           # fișierul real e ca.crt
vim /var/lib/kubelet/config.yaml  # clientCAFile: /etc/kubernetes/pki/ca.crt
systemctl enable --now kubelet    # enable = persistent după reboot; --now = și pornește
systemctl restart kubelet
exit
k get nodes -w
```

**De ce:** kubelet e singura componentă care nu rulează ca pod — e un serviciu systemd. Când un nod e NotReady,
ordinea de lucru la examen e mereu: `systemctl status kubelet` → `journalctl -u kubelet` → fișierele de config.

**Unde stă configurația kubelet (de reținut):**
- `/var/lib/kubelet/config.yaml` — KubeletConfiguration (CA, staticPodPath, cgroupDriver, clusterDNS)
- `/etc/kubernetes/kubelet.conf` — kubeconfig-ul cu care kubelet vorbește cu API server-ul
- `/usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf` (kubeadm; în kind: `/etc/systemd/system/kubelet.service.d/`) — flag-uri și path-ul binarului
  (dacă îl modifici: `systemctl daemon-reload`)

**Capcane:** să uiți `enable` (pierzi punctele pentru „persistent”); să editezi drop-in-ul fără `daemon-reload`;
binarul mutat (`which kubelet` vs `ExecStart=`).
