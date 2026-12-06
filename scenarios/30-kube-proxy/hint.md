Indiciu: Service-ul are endpoints, deci selectorul e corect. Cine transformă un ClusterIP în reguli
iptables pe fiecare nod? Uită-te la podurile acelei componente în `kube-system` și citește-le **logurile**.
Config-ul lor vine dintr-un ConfigMap montat ca volum. Compară căile din config cu ce e montat efectiv.
Și gândește-te ce se întâmplă cu un pod când îi modifici ConfigMap-ul.
