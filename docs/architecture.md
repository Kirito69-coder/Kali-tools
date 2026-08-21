# Architecture V1

KaliTools est organisé autour d’un CLI mince (`bin/kalitools`) qui charge des modules spécialisés. Le cœur ne remplace pas APT : il valide le contexte, résout les entrées du registre, demande à APT de simuler ou d’exécuter l’opération, puis vérifie et persiste le résultat.

| Module | Responsabilité |
| --- | --- |
| `core.sh` | Constantes, chemins, privilèges et codes de sortie. |
| `detect_os.sh` | Lecture de `/etc/os-release`, détection OS et architecture. |
| `system_check.sh` | Dépendances, APT/dpkg, réseau et espace disque. |
| `apt_backend.sh` | Interrogation et invocation contrôlée de `apt-get`, `apt-cache` et `dpkg-query`. |
| `tool_registry.sh` | Catalogue statique et profils. |
| `installer.sh` | Résolution, plan, dry-run, installation idempotente et rapport. |
| `verifier.sh` | Contrôle paquet, version et présence dans `PATH`. |
| `state.sh` | État persistant et ownership. |
| `lock.sh` | Exclusion mutuelle des opérations. |
| `security.sh` | Politique anti-dépôt Kali et exclusions spéciales. |
| `rollback.sh` | Désinstallation prudente des paquets réellement possédés. |

## Séquence d’une opération mutante

```text
CLI → prérequis → politique de sécurité → lock KaliTools → APT/dpkg
    → vérification → état persistant → rapport → libération du lock
```

Les verrous APT/dpkg ne sont jamais supprimés ni contournés. Le lock KaliTools est acquis avant l’appel au gestionnaire natif.
