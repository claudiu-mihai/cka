Indiciu: un pod Pending *fără niciun eveniment* `FailedScheduling` înseamnă că nimeni nu încearcă să-l
programeze. Uită-te la `kubectl -n kube-system get pods`, apoi pe nod la `crictl ps -a | grep sched`.
Containerul s-ar putea să nici nu pornească: atunci găsești motivul în `journalctl -u kubelet` sau în `kubectl describe pod`.
Sunt **două** greșeli.
