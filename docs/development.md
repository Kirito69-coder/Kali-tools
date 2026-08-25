# Guide de Développement - KaliTools Cross-Distro

Ce document décrit comment étendre l'outil, valider les modifications et exécuter le pipeline d'assurance qualité avant de soumettre des changements au dépôt.

## Organisation du code

* **`bin/kalitools`** : Point d'entrée de la CLI. Gère l'analyse d'arguments, l'initialisation de l'environnement, le routage des commandes et les appels aux modules.
* **`lib/`** : Contient tous les modules réutilisables (logique métier). Aucun module de cette bibliothèque ne doit effectuer d'impression directe ou de blocage interactif s'il peut être appelé dans un autre contexte, sauf les fonctions explicitement prévues pour cela.
* **`config/`** : Fichiers de catalogue (`tools.conf`) et de profils (`profiles.conf`).
* **`tests/`** : Suite de tests Bats, divisée en tests unitaires (`unit/`) et tests d'intégration (`integration/`).

---

## Commandes de validation QA (Locales)

Avant de pousser des modifications sur la branche principale, vous devez valider la syntaxe, le style et le comportement fonctionnel de l'outil.

### 1. Analyse syntaxique Bash
Valide qu'il n'y a pas d'erreur de syntaxe de base dans les scripts :
```bash
bash -n bin/kalitools lib/*.sh install.sh
```

### 2. Formatage du code
Vérifie la conformité stylistique (nécessite `shfmt`) :
```bash
shfmt -d bin/kalitools lib/*.sh install.sh tests/unit/*.bats tests/integration/*.bats
```
Pour appliquer automatiquement le formatage :
```bash
shfmt -w bin/kalitools lib/*.sh install.sh tests/unit/*.bats tests/integration/*.bats
```

### 3. Analyse statique (ShellCheck)
Vérifie la qualité du code et les erreurs logiques communes (nécessite `shellcheck`) :
```bash
shellcheck -x -S error bin/kalitools lib/*.sh install.sh
```

### 4. Exécution des tests Bats
Pour lancer l'ensemble des tests unitaires :
```bash
bats tests/unit/*.bats
```

Pour lancer les tests d'intégration :
```bash
bats tests/integration/*.bats
```

### Pipeline CI complet (une seule commande)
Exécutez toutes les étapes de la CI localement dans l'ordre :
```bash
bash -n bin/kalitools lib/*.sh install.sh \
  && shfmt -d bin/kalitools lib/*.sh install.sh tests/unit/*.bats tests/integration/*.bats \
  && shellcheck -x -S error bin/kalitools lib/*.sh install.sh \
  && bats tests/unit/*.bats \
  && bats tests/integration/*.bats
```

---

## Ajouter un nouvel outil au registre

Pour ajouter un outil au catalogue :
1. Modifiez `config/tools.conf`.
2. Ajoutez une ligne respectant le format :
   `tool_id|nom_affichage|catégorie|description|paquet_apt|architectures|méthode|risque|requis_root|services|requis_kernel|supporté|exécutable`
3. Vérifiez sa validité en lançant `./bin/kalitools list`.
