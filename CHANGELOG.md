# Changelog

## 1.1.1

- Correction du parsing des compteurs de rapport (séparateur newline au lieu d'espace)
- Câblage complet de l'option `--report FILE` (écriture du rapport dans le chemin demandé)
- Documentation : clarification de la TUI comme interface terminal (non graphique)
- Documentation : ajout des emplacements des rapports V1.1 et des options de diagnostic dans le guide de dépannage
- Documentation : ajout des commandes CI locales complètes dans le guide de développement

## 1.1.0

- Barre de progression CLI et TUI avec support TTY et sortie ligne par ligne
- Rapport d'opération structuré avec états standardisés (success, already_present, unavailable, failed, skipped)
- Options `--no-progress` et `--report FILE` ajoutées au CLI
- TUI mise à jour avec propositions de consultation du rapport après opération
- Modules `lib/progress.sh` et `lib/report.sh` ajoutés

## 1.0.0

- Première V1 du CLI cross-distribution.
