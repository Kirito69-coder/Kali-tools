# KaliTools Cross-Distro

**KaliTools Cross-Distro** est un orchestrateur CLI Bash pour installer et maintenir une sélection contrôlée d’outils de cybersécurité sur **Debian, Ubuntu et Linux Mint**, sans ajouter de dépôt Kali et sans transformer l’hôte en distribution hybride.

> Le gestionnaire de paquets de la distribution reste responsable des dépendances, des conflits, des versions et du cycle de vie système.

## Statut

Cette livraison constitue une **V1 expérimentale**. Elle cible Bash 5.x, APT/dpkg et les architectures `amd64` et `arm64`. La méthode d’installation disponible est `NATIVE`, via les dépôts configurés par l’utilisateur.

## Installation locale

```bash
git clone <URL_DU_DEPOT> kalitools
cd kalitools
sudo install -Dm755 bin/kalitools /usr/local/bin/kalitools
sudo install -dm755 /etc/kalitools
sudo cp -r config/. /etc/kalitools/
```

Pour un essai sans installation système :

```bash
./bin/kalitools check
```

Le CLI utilise `/var/lib/kalitools` et `/var/lock/kalitools.lock` lorsqu’il dispose des permissions nécessaires. Sinon, il se replie dans un répertoire temporaire et signale les limites rencontrées.

## Commandes principales

| Commande | Fonction |
| --- | --- |
| `kalitools check` | Vérifie l’OS, l’architecture, APT, les sources et l’accès réseau. |
| `kalitools list` | Affiche le catalogue V1. |
| `kalitools list --category network` | Filtre le catalogue par catégorie. |
| `kalitools install nmap` | Simule puis installe un outil natif. |
| `kalitools install --profile network` | Installe un profil contrôlé. |
| `kalitools install --dry-run --profile web` | Affiche le plan et la simulation APT sans modification. |
| `kalitools status` | Affiche les versions, sources et propriétaires suivis. |
| `kalitools verify` | Vérifie l’état des paquets et des exécutables. |
| `kalitools update nmap` | Met à jour un paquet via APT. |
| `kalitools update-tools` | Met à jour uniquement les paquets possédés par KaliTools. |
| `kalitools remove nmap` | Supprime seulement un paquet installé par KaliTools. |

Les options `--verbose`, `--quiet` et `--dry-run` peuvent être combinées avec les commandes concernées.

## Principes de sécurité

KaliTools ne modifie pas les sources APT, n’ajoute pas `kali-rolling`, ne contourne pas les verrous APT/dpkg, ne force pas de version et n’accorde pas automatiquement de privilèges SUID ou de capacités Linux. Un dépôt Kali déjà présent est signalé et bloque les opérations mutantes afin d’éviter un système hybride.

L’état distingue un paquet **déjà présent avant KaliTools** (`system`) d’un paquet installé par KaliTools (`kalitools`). Cette distinction protège les paquets et dépendances partagés lors d’une désinstallation. Les configurations personnelles ne sont pas supprimées par le désinstallateur V1.

Les journaux sont locaux, sans télémétrie. Ils sont écrits sous `/var/lib/kalitools/logs` lorsque cela est possible. Les secrets, mots de passe, clés SSH et fichiers personnels ne sont pas collectés.

## Codes de sortie

| Code | Signification |
| ---: | --- |
| 0 | Succès |
| 1 | Erreur générale |
| 2 | Argument invalide |
| 3 | OS ou architecture non supporté(e) |
| 4 | Privilèges insuffisants |
| 5 | Dépendance manquante |
| 6 | Réseau ou dépôt inaccessible |
| 7 | Installation partielle |
| 8 | Opération déjà en cours |
| 9 | Erreur de sécurité |
| 10 | Outil non supporté |

## Limites V1

La V1 ne fournit pas d’interface graphique, de conteneur obligatoire, d’installation hors ligne complète, de support Fedora/Arch, de compilation universelle, de téléchargement arbitraire depuis GitHub, de modification du noyau, de configuration Wi-Fi, d’exploitation automatisée ou de télémétrie. Elle ne garantit pas qu’une mise à jour système ne changera jamais une bibliothèque utilisée par un outil ; elle garantit seulement que KaliTools ne lance pas une mise à jour système indépendante et arbitraire.

## Développement

Les modules sont séparés dans `lib/`, le registre est dans `config/`, et les tests se trouvent dans `tests/`. Le pipeline recommandé est :

```text
shfmt → ShellCheck → Bats
```

Consultez `docs/architecture.md`, `docs/security.md` et `docs/testing.md` pour les détails.
