# Tests V1

Les tests doivent être exécutés dans une machine virtuelle ou un conteneur de test. Les commandes d’installation et de suppression ne doivent pas être lancées sur une machine de production sans sauvegarde.

## Vérification statique

```bash
bash -n bin/kalitools lib/*.sh
shellcheck bin/kalitools lib/*.sh
shfmt -d bin/kalitools lib/*.sh
```

## Tests fonctionnels sans modification

```bash
./bin/kalitools --help
./bin/kalitools check
./bin/kalitools list
./bin/kalitools list --category network
./bin/kalitools install --dry-run nmap
./bin/kalitools install --dry-run --profile essential
```

Le dry-run doit utiliser la simulation APT et ne doit ni installer, ni supprimer, ni modifier les sources ou la configuration.

## Matrice minimale

| Système | Architecture | Contrôles |
| --- | --- | --- |
| Ubuntu LTS | amd64 | `check`, `list`, dry-run, installation réelle contrôlée |
| Ubuntu LTS | arm64 | `check`, `list`, dry-run, installation réelle contrôlée |
| Debian stable | amd64 | `check`, `list`, dry-run, installation réelle contrôlée |
| Debian stable | arm64 | `check`, `list`, dry-run, installation réelle contrôlée |
| Linux Mint supportée | amd64 | `check`, `list`, dry-run, installation réelle contrôlée |

## Scénarios de sécurité

Il faut vérifier qu’un second processus reçoit le code 8, qu’un OS non ciblé reçoit le code 3, qu’un dépôt Kali existant bloque une opération mutante, qu’un paquet préexistant est marqué `system`, qu’une suppression conserve ce paquet et qu’une panne APT laisse l’état déjà vérifié intact.
