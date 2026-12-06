Indiciu: pe nod, `systemctl status kubelet` (uită-te la codul de ieșire: `203/EXEC` înseamnă că systemd nu poate porni
binarul) și `journalctl -u kubelet -n 30 --no-pager`. `systemctl cat kubelet` îți arată toate fișierele
de unit/drop-in. Sunt **două** greșeli, iar a doua apare abia după ce o rezolvi pe prima.
