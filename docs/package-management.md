# Gestion des paquets

KaliTools utilise `apt-cache` et `dpkg-query` pour observer l’état, puis `apt-get` pour simuler, installer, mettre à jour ou supprimer. Les relations `Depends`, `Recommends`, `Conflicts`, `Breaks` et `Replaces` restent entièrement gérées par le système de paquets.

Le programme ne tente pas de reconstruire une résolution de dépendances, ne remplace pas les paquets de la distribution et ne supprime jamais les verrous APT/dpkg. Les sources existantes sont lues mais ne sont ni réécrites ni complétées par un dépôt Kali.
