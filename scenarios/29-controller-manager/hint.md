Indiciu: urmează lanțul Deployment → ReplicaSet → Pod (`kubectl -n cm-lab get deploy,rs,pods`).
Unde se rupe lanțul și cine e responsabil pentru veriga aceea? Fiecare tip de obiect are propriul controller,
iar toate controllerele rulează în același proces. Citește-i flagurile cu atenție.
