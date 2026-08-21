#!/usr/bin/env bash

# Terminal User Interface for KaliTools Cross-Distro.
# Sourced by bin/kalitools.

cmd_tui() {
    # Check if run within an interactive terminal
    if [[ ! -t 0 || ! -t 1 ]]; then
        printf "[ERROR] Un terminal interactif est requis pour lancer la TUI.\n" >&2
        return "$EXIT_ARGUMENT"
    fi

    init_runtime || return "$EXIT_GENERAL"

    local choice
    while true; do
        clear
        printf '==================================================\n'
        printf '         KaliTools Cross-Distro TUI V1            \n'
        printf '==================================================\n'
        printf '1. Vérifier le système (check)\n'
        printf '2. Consulter le catalogue des outils (list)\n'
        printf '3. Installer un outil spécifique\n'
        printf '4. Installer un profil complet\n'
        printf '5. Statut des outils installés (status)\n'
        printf '6. Vérifier l'\''intégrité des outils (verify)\n'
        printf '7. Mettre à jour les outils possédés (update-tools)\n'
        printf '8. Supprimer un outil\n'
        printf '9. Quitter\n'
        printf '==================================================\n'
        printf 'Choisissez une option [1-9] : '
        read -r choice

        case "$choice" in
            1)
                clear
                cmd_check
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            2)
                clear
                cmd_list ""
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            3)
                clear
                printf '--- Liste des outils disponibles ---\n\n'
                local -a tools=()
                local -a tool_ids=()
                local count=0
                while IFS='|' read -r id name cat desc pkg archs method risk root serv kern supp exec; do
                    ((count++))
                    tools+=("$name ($id) - $desc")
                    tool_ids+=("$id")
                    printf '%2d) %-15s : %s\n' "$count" "$id" "$desc"
                done < <(registry_list "")
                
                if ((count == 0)); then
                    printf 'Aucun outil disponible.\n'
                else
                    printf '\nSélectionnez un numéro pour installer (ou 0 pour annuler) : '
                    local selection
                    read -r selection
                    if [[ "$selection" =~ ^[1-9][0-9]*$ ]] && ((selection <= count)); then
                        local selected_id="${tool_ids[$((selection - 1))]}"
                        printf '\nInstallation de %s...\n' "$selected_id"
                        with_mutating_lock install_targets "$selected_id"
                    fi
                fi
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            4)
                clear
                printf '--- Liste des profils disponibles ---\n\n'
                local -a profiles=()
                local count=0
                while read -r p; do
                    ((count++))
                    profiles+=("$p")
                    printf '%2d) Profil: %s\n' "$count" "$p"
                done < <(registry_profiles)
                
                if ((count == 0)); then
                    printf 'Aucun profil disponible.\n'
                else
                    printf '\nSélectionnez un numéro pour installer (ou 0 pour annuler) : '
                    local selection
                    read -r selection
                    if [[ "$selection" =~ ^[1-9][0-9]*$ ]] && ((selection <= count)); then
                        local selected_profile="${profiles[$((selection - 1))]}"
                        printf '\nInstallation du profil %s...\n' "$selected_profile"
                        with_mutating_lock install_profile "$selected_profile"
                    fi
                fi
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            5)
                clear
                cmd_status
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            6)
                clear
                cmd_verify
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            7)
                clear
                printf 'Mise à jour des outils possédés par KaliTools...\n'
                with_mutating_lock cmd_update_tools
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            8)
                clear
                printf '--- Outils installés/suivis ---\n\n'
                local -a installed_tools=()
                local count=0
                while IFS='|' read -r id package version source method timestamp status ownership executable; do
                    if [[ -n "$id" && "$status" == "installed" ]]; then
                        ((count++))
                        installed_tools+=("$id")
                        printf '%2d) %-15s (paquet: %s, propriétaire: %s)\n' "$count" "$id" "$package" "$ownership"
                    fi
                done < <(state_all)
                
                if ((count == 0)); then
                    printf 'Aucun outil suivi n'\''est actuellement installé.\n'
                else
                    printf '\nSélectionnez un numéro à désinstaller (ou 0 pour annuler) : '
                    local selection
                    read -r selection
                    if [[ "$selection" =~ ^[1-9][0-9]*$ ]] && ((selection <= count)); then
                        local selected_id="${installed_tools[$((selection - 1))]}"
                        printf '\nSuppression de %s...\n' "$selected_id"
                        with_mutating_lock remove_tool "$selected_id"
                    fi
                fi
                printf '\nAppuyez sur Entrée pour revenir au menu...'
                read -r _
                ;;
            9)
                printf 'Fermeture de la TUI. Au revoir !\n'
                break
                ;;
            *)
                printf 'Option invalide. Veuillez saisir un nombre entre 1 et 9.\n'
                sleep 1
                ;;
        esac
    done
}
