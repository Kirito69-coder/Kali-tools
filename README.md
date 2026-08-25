# KaliTools Cross-Distro

**KaliTools Cross-Distro** est un orchestrateur en ligne de commande (CLI/TUI) écrit en Bash pour installer et maintenir de façon contrôlée des outils de cybersécurité populaires sur des distributions basées sur Debian (Debian, Ubuntu, Linux Mint). 

Il utilise exclusivement les **paquets natifs** déjà fournis par les dépôts configurés de votre système hôte. Il ne télécharge aucun dépôt externe ou tierce partie, et n'ajoute pas les dépôts Kali Linux à votre système, évitant ainsi de transformer votre hôte en un système hybride instable.

---

## Fonctionnalités clés

* **Sûr et respectueux :** Aucun ajout de dépôt externe (comme `kali-rolling`), préservation complète de vos verrous et configurations APT/dpkg.
* **Double interface :** Interface CLI classique et interface TUI interactive en terminal (via la commande `tui`).
* **Suivi de l'ownership :** Distingue les paquets installés par KaliTools (`kalitools`) des paquets déjà présents sur le système hôte (`system`) afin de ne jamais supprimer de dépendances ou de paquets vitaux lors d'une désinstallation.
* **Mode Dry-run :** Permet de simuler toutes les installations et suppressions via le moteur d'APT sans altérer l'hôte.

---

## Installation et configuration rapide

Pour essayer l'orchestrateur localement sans l'installer sur le système :

```bash
git clone https://github.com/Kirito69-coder/Kali-tools.git
cd Kali-tools
./install.sh check
```

Pour effectuer une installation système globale :

```bash
sudo install -Dm755 bin/kalitools /usr/local/bin/kalitools
sudo install -dm755 /etc/kalitools
sudo cp -r config/. /etc/kalitools/
```

---

## Utilisation

Le script d'installation racine `./install.sh` sert de relais vers l'orchestrateur.

| Commande | Action |
| --- | --- |
| `./install.sh check` | Vérifie l'OS, l'architecture, la connectivité et la politique de sécurité. |
| `./install.sh list` | Affiche les outils supportés du catalogue. |
| `./install.sh status` | Montre l'état des outils gérés (version, source et propriétaire). |
| `./install.sh verify` | Vérifie la cohérence entre l'état local et la présence des paquets. |
| `./install.sh install <outil>` | Installe un outil via APT natif. |
| `./install.sh install --profile <profil>` | Installe un groupe d'outils prédéfinis. |
| `./install.sh install --dry-run <outil>` | Simule l'installation sans modification. |
| `./install.sh install --no-progress <outil>` | Installe sans barre de progression. |
| `./install.sh install --report <fichier> <outil>` | Enregistre le rapport dans un fichier. |
| `./install.sh remove <outil>` | Supprime de façon prudente un outil possédé par KaliTools. |
| `./install.sh tui` | Lance l'interface terminal interactive (TUI). |

---

## Structure du projet

* **`bin/`** : L'exécutable orchestrateur principal (`kalitools`).
* **`lib/`** : Logiciel sous-jacent découpé en modules Bash spécialisés (`state`, `security`, `lock`, `tui`, `progress`, `report`, etc.).
* **`config/`** : Définition des profils et outils supportés.
* **`docs/`** : Documentation technique détaillée (architecture, sécurité, cycle de vie, développement, etc.).
* **`tests/`** : Suite de tests Bats (unitaires et intégration).
