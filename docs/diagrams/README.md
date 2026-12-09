# Scheme de arhitectură

- `arhitectura-lab.svg`: clusterul din laborator (kind + lima). Folosită în wiki, pagina Arhitectura.
- `cluster-tipic.svg`: un cluster de producție cu 3 noduri de control. Folosită în wiki, pagina Cluster-tipic.
- `cluster-tipic.html`: varianta interactivă (clic pe componente), generată.
- `cka-arhitectura.html`: varianta interactivă a schemei din laborator. Sursă pentru CSS-ul reutilizat de `build.py`.
- `build.py`: regenerează cele două SVG-uri și `cluster-tipic.html` (`python3 build.py`).

Imaginile din wiki se referă la `raw.githubusercontent.com/wiki/claudiu-mihai/cka/images/`; după regenerare copiezi SVG-urile în `images/` din repo-ul wiki.
