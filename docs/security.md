# Sécurité V1

## Politique de provenance

Le registre associe chaque identifiant à un paquet connu et à la méthode `NATIVE`. L’installation passe exclusivement par APT et les sources déjà configurées sur l’hôte. KaliTools n’ajoute pas de dépôt, ne télécharge pas de binaire arbitraire et ne désactive pas les signatures.

## Ownership

Avant l’installation, le programme observe si le paquet existe déjà. Un paquet préexistant reçoit la propriété `system`; un paquet effectivement installé par KaliTools reçoit la propriété `kalitools`. La commande `remove` ne supprime automatiquement que cette dernière catégorie.

## Atomicité pragmatique

APT conserve sa propre résolution des dépendances. L’état est enregistré outil par outil après vérification, de sorte qu’une relance ne réinstalle pas inutilement les paquets déjà présents. La V1 ne promet pas de rollback système complet : un snapshot, Timeshift ou une sauvegarde restent nécessaires pour cela.

## Privilèges

Les opérations qui modifient le système exigent root ou sudo. KaliTools n’ajoute pas de bit SUID, ne modifie pas les capacités Linux, n’active pas de service et ne change pas le noyau.

## Données

Les logs restent locaux. Aucun nom d’utilisateur, fichier personnel, historique shell, secret, clé SSH ou adresse IP n’est collecté volontairement. Il n’existe pas de télémétrie V1.
