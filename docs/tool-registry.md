# Registre d’outils

Le registre statique `config/tools.conf` utilise des lignes séparées par `|`. Il décrit l’identifiant, le nom affiché, la catégorie, la description, le paquet, les architectures, la méthode, le risque d’installation, les privilèges, les services, les exigences kernel, le support et l’exécutable attendu.

Les profils de `config/profiles.conf` sont des ensembles explicites d’identifiants. Ils ne sont pas des méta-paquets Kali et n’installent jamais une collection non contrôlée.

La V1 contient notamment Nmap, Wireshark, Tcpdump, SQLMap, Gobuster, Nikto, GDB, Hydra, John the Ripper et Binwalk. La disponibilité finale dépend des sources APT configurées sur l’hôte.
