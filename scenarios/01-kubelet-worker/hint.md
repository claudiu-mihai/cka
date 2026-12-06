Indiciu: pe nod, `systemctl status kubelet` îți spune dacă rulează **și** dacă e enabled.
Dacă după start cade imediat, `journalctl -u kubelet -n 50 --no-pager` arată eroarea exactă (caută un path).
