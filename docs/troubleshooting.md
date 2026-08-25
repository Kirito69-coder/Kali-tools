# Guide de Dépannage (Troubleshooting) - KaliTools Cross-Distro

Ce guide fournit des procédures de dépannage opérationnelles sûres pour résoudre les incidents courants lors de l'utilisation de KaliTools.

---

## 1. Conflit de Verrou (Lock Conflict)

**Symptôme :** KaliTools retourne le code de sortie `8` (opération déjà en cours) alors qu'aucune autre instance de KaliTools ne semble tourner.

### Cause
Une instance précédente de KaliTools a été interrompue brutalement (par exemple, par un signal `SIGKILL` ou une perte d'alimentation) sans avoir le temps de libérer son fichier de verrou.

### Procédure de résolution sécurisée
1. Vérifiez si un autre processus `kalitools` s'exécute réellement :
   ```bash
   ps aux | grep kalitools
   ```
2. Si aucun processus actif n'est en cours, supprimez manuellement le fichier de verrou :
   ```bash
   # Si exécuté en root/système :
   sudo rm -f /var/lock/kalitools.lock
   # Si exécuté en mode utilisateur (repli temporaire) :
   rm -f /tmp/kalitools-state/kalitools.lock
   ```

---

## 2. Blocage des verrous APT/dpkg

**Symptôme :** APT signale qu'un verrou est déjà détenu par un autre processus (par exemple, `unattended-upgrades`).

### Résolution sécurisée
**Ne supprimez jamais les fichiers de verrou système `/var/lib/dpkg/lock` ou `/var/lib/apt/lists/lock`.** Cela pourrait corrompre la base de données des paquets.
* Attendez quelques minutes que la mise à jour automatique du système se termine.
* Si le blocage persiste, identifiez le processus responsable :
   ```bash
   sudo lsof /var/lib/dpkg/lock
   ```
   Puis tuez proprement ce processus avec `sudo kill <PID>`.

---

## 3. Alerte de Sécurité : Dépôt Kali détecté

**Symptôme :** KaliTools bloque les opérations d'installation ou de mise à jour avec le code `9` (erreur de sécurité) en indiquant qu'un dépôt Kali a été détecté.

### Cause
Conformément à sa politique de sécurité, KaliTools refuse toute action mutante si le système hôte est configuré pour interroger les serveurs de dépôts officiels de Kali Linux. Cela évite d'introduire des paquets incompatibles ou de corrompre le système en en faisant une distribution hybride.

### Résolution
* Pour continuer à utiliser KaliTools, vous devez retirer les dépôts Kali de vos sources APT :
  Examinez `/etc/apt/sources.list` et les fichiers sous `/etc/apt/sources.list.d/` pour commenter ou enlever les lignes contenant `kali.org`.
* Mettez à jour votre cache de paquets :
  ```bash
  sudo apt-get update
  ```

---

## 4. Désynchronisation de l'état persistant

**Symptôme :** Un paquet a été supprimé manuellement via `apt-get remove` mais KaliTools le liste toujours comme `installed` lors du `status`.

### Résolution sécurisée
* **Ne modifiez pas et ne supprimez pas directement le fichier d'état `/var/lib/kalitools/installations` ou son équivalent temporaire.**
* Lancez la commande de vérification intégrée pour identifier précisément l'incohérence :
  ```bash
  ./bin/kalitools verify
  ```
* Si la commande signale une incohérence (comme `état incohérent ou exécutable introuvable`), vous devez synchroniser l'état en supprimant l'outil géré ou en le réinstallant proprement via KaliTools :
  ```bash
   # Pour supprimer l'enregistrement incohérent de l'état :
   ./bin/kalitools remove nmap
   
   # Pour réinstaller proprement l'outil :
   ./bin/kalitools install nmap
  ```

---

## 5. Rapports d'opération V1.1

**Symptôme :** Vous souhaitez consulter un rapport précédent ou comprendre où KaliTools écrit ses rapports.

### Emplacements des rapports
* **Rapports automatiques :** `KaliTools` écrit un rapport détaillé dans `/var/lib/kalitools/reports/` (ou le répertoire défini par `KALITOOLS_REPORT_DIR`) après chaque installation réelle.
* **Nom de fichier :** `<timestamp-UTC>-<opération>.log` (ex. `2026-08-24T10:53:36Z-install.log`).
* **Mode simulation (dry-run) :** Le rapport de simulation s'affiche dans la sortie standard mais n'est pas écrit sur disque par défaut.

### Exporter un rapport vers un emplacement choisi
Utilisez l'option `--report` pour copier le rapport dans un fichier spécifique :
```bash
./bin/kalitools --report /chemin/vers/rapport.log install nmap
```

### Options de diagnostic
* `./bin/kalitools check` — Affiche l'état du système, les sources APT et la politique de sécurité.
* `./bin/kalitools status` — Liste les outils suivis avec leur version, source et propriétaire.
* `./bin/kalitools verify` — Vérifie la cohérence entre l'état interne et les paquets réellement installés.
* `./bin/kalitools --dry-run install <outil>` — Simule l'installation sans rien modifier ; le rapport de simulation résume les actions qui seraient effectuées.
