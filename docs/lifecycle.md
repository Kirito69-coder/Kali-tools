# Cycle de vie

Une installation commence par une détection de contexte et une simulation APT. Après confirmation, KaliTools délègue l’installation à APT, vérifie chaque outil, puis enregistre la version, la source, la méthode, l’horodatage, le statut et l’ownership.

Une mise à jour système reste du ressort de la distribution. `update-tools` ne met à jour que les paquets suivis comme installés par KaliTools, via la résolution normale d’APT. La suppression ne concerne que les paquets possédés par KaliTools et ne supprime pas les configurations personnelles.
