# Instructions pour les Agents IA (AGENTS.md) - KaliTools Cross-Distro

Ce fichier fournit aux agents IA les informations essentielles pour comprendre l'architecture du projet, les règles de style de code, les contraintes de sécurité et le pipeline de validation.

---

## 1. Description du Projet

**KaliTools Cross-Distro** est un orchestrateur en ligne de commande (CLI et TUI) écrit en Bash pour installer et gérer une sélection d'outils de sécurité via les **paquets natifs** des distributions cibles (Debian, Ubuntu, Linux Mint). 
* Règle absolue : **Le système hôte reste maître de son cycle de vie.** KaliTools n'ajoute aucun dépôt externe (pas de dépôts Kali) et n'effectue aucune opération sans validation préalable de l'utilisateur ou du mode dry-run.

---

## 2. Structure et Architecture du Dépôt

L'architecture est structurée de la manière suivante :

* **`bin/kalitools`** : Le point d'entrée unique (orchestrateur). Il analyse les arguments CLI, initialise l'environnement de runtime et route vers les commandes.
* **`lib/`** : Logique métier modulaire découpée en scripts d'extension sourcés par l'orchestrateur.
  - `core.sh` : Constantes de sortie, codes d'erreur et utilitaires globaux.
  - `lock.sh` : Gestion de l'exclusion mutuelle.
  - `state.sh` : Persistance de l'état d'installation et de l'ownership.
  - `security.sh` : Validation de la politique d'exclusion des dépôts Kali.
  - `tui.sh` : L'interface utilisateur interactive (TUI).
* **`config/`** : Contient les catalogues statiques de profils (`profiles.conf`) et d'outils (`tools.conf`).
* **`docs/`** : Fichiers de documentation conceptuelle, de développement et de dépannage.
* **`tests/`** : Divisés en tests unitaires (`unit/`) et tests d'intégration (`integration/`).

---

## 3. Style de Code et Règles Bash

Toute modification de code ou ajout de script doit respecter les directives suivantes :

1. **Bash 5.x** : Utilisez des fonctionnalités Bash récentes. Pas de syntaxe POSIX restreinte inutilement.
2. **Robustesse et Extglob** :
   - Activez les extglobs si nécessaire (utilisé pour le nettoyage de chaînes : `shopt -s extglob`).
   - Assurez-vous d'avoir `set -u` pour éviter les variables non définies.
3. **Namespace et Imports** :
   - Tous les scripts de bibliothèque (`lib/*.sh`) sont sourcés par `bin/kalitools` (ou les fichiers de tests) et partagent le même espace de nommage global.
   - Les imports de scripts se font via des chemins résolus dynamiquement à partir de la racine : `source "$ROOT_DIR/lib/nom_du_module.sh"`.
4. **Vérification de l'interactivité** :
   - La TUI doit être protégée en vérifiant si l'entrée et la sortie sont connectées à un terminal interactif : `[[ -t 0 && -t 1 ]]`.

---

## 4. Contraintes de Sécurité et Garanties Système

1. **Locks** : Toute opération mutante (écriture dans la base de données d'état, appel à APT) doit obligatoirement obtenir le verrou d'exécution (`lock_acquire` de `lib/lock.sh`).
2. **Contrôle d'anti-hybridation** : Toute tentative de modification système (installation, mise à jour) doit être bloquée si un dépôt officiel Kali Linux est détecté dans les sources APT du système hôte (retourne le code d'erreur `9`).
3. **Suivi d'ownership** :
   - Si un paquet est déjà présent sur le système avant l'exécution de KaliTools, il est marqué `system`.
   - Si KaliTools installe effectivement le paquet, il est marqué `kalitools`.
   - La commande de désinstallation (`remove`) ne doit en aucun cas supprimer un paquet marqué `system`.

---

## 5. Pipeline de Validation QA

Avant de soumettre un commit, vous devez exécuter et valider localement les étapes de l'intégration continue :

```bash
# 1. Vérification de la syntaxe Bash
bash -n bin/kalitools lib/*.sh install.sh

# 2. Vérification du formatage de code (avec shfmt)
shfmt -d bin/kalitools lib/*.sh install.sh tests/unit/*.bats tests/integration/*.bats

# 3. Analyse statique rigoureuse (avec ShellCheck)
shellcheck -x -S error bin/kalitools lib/*.sh install.sh

# 4. Exécution de la suite complète de tests Bats (unitaires et intégration)
bats tests/unit/*.bats
bats tests/integration/*.bats
```

---

## 6. Variables d'Environnement pour les Tests

Lors de l'écriture ou de l'exécution de tests BATS, isolez toujours le runtime en surchargeant les variables d'environnement suivantes dans le bloc `setup()` :

```bash
export KALITOOLS_STATE_DIR="$BATS_SUITE_TMPDIR/state"
export KALITOOLS_LOG_DIR="$BATS_SUITE_TMPDIR/logs"
export KALITOOLS_LOCK_FILE="$BATS_SUITE_TMPDIR/kalitools.lock"
```
