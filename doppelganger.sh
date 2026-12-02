#!/usr/bin/env bash
# Modul DOPPELGANGER (OSINT) - Username Tracker

if [ -f "./bxp_libcore.sh" ]; then source ./bxp_libcore.sh; fi

# Daftar platform target (URL pattern)
PLATFORMS=(
    "GitHub:https://github.com/"
    "Instagram:https://www.instagram.com/"
    "TikTok:https://www.tiktok.com/@"
    "Reddit:https://www.reddit.com/user/"
    "Twitter:https://twitter.com/"
    "Pinterest:https://www.pinterest.com/"
    "Twitch:https://www.twitch.tv/"
    "GitLab:https://gitlab.com/"
    "Steam:https://steamcommunity.com/id/"
    "Medium:https://medium.com/@"
)

trace_username() {
    local username="$1"
    local found_count=0
    
    echo -e "\n  ${Y}[*] Tracing Username: ${W}$username${N}"
    echo -e "  ${C}--------------------------------------------------${N}"
    
    for platform_data in "${PLATFORMS[@]}"; do
        local platform=$(echo "$platform_data" | cut -d':' -f1)
        local url_prefix=$(echo "$platform_data" | cut -d':' -f2-)
        local target_url="${url_prefix}${username}"
        
        echo -ne "  ${C}[*] Checking $platform...${N} "
        
        # Pake curl buat ngecek status code (200 = ada, 404 = gak ada)
        # -L buat follow redirect, -o /dev/null biar ga nampilin HTML, -w "%{http_code}" buat ambil status
        local status_code=$(command curl -s -L -o /dev/null -w "%{http_code}" -A "Mozilla/5.0" --max-time 5 "$target_url")
        
        if [ "$status_code" == "200" ]; then
            echo -e "${G}[ FOUND ]${N}"
            echo -e "      ${Y}└─ $target_url${N}"
            echo "$username | $platform | $target_url" >> .doppelganger_results.tmp
            ((found_count++))
        elif [ "$status_code" == "404" ]; then
            echo -e "${R}[ NOT FOUND ]${N}"
        else
            echo -e "${Y}[ ERROR: $status_code ]${N}"
        fi
    done
    
    echo -e "  ${C}--------------------------------------------------${N}"
    echo -e "  ${G}[*] Scan complete. Found ${W}$found_count${N}${G} profiles.${N}"
}

while true; do
    clear
    bxp_ascii_title "DOPPELGANGER"

    if [ "$(id -u)" -eq 0 ]; then STATUS_TXT="${G}[+] ROOT MODE${N}"; else STATUS_TXT="${R}[!] NON-ROOT MODE${N}"; fi

    echo -e "${C}  ==================================================${N}"
    echo -e "     ${W}DOPPELGANGER RECONNAISSANCE${N}"
    echo -e "     Status: ${STATUS_TXT}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  \033[1;32m[1]\033[0m  ${W}Trace Single Username${N}"
    echo ""
    echo -e "  \033[1;32m[2]\033[0m  ${W}Trace Multi-Usernames (From File)${N}"
    echo ""
    echo -e "  \033[1;32m[3]\033[0m  ${W}Export Results to TXT${N}"
    echo ""
    echo -e "  \033[1;31m[0]\033[0m  ${W}Back to OSINT Menu${N}"
    echo ""
    echo -e "${C}  --------------------------------------------------${N}"
    echo ""
    echo -ne "  ${Y}Select option > ${N}"
    read -r choice

    case "$choice" in
        1)
            while true; do
                echo ""
                read -p "  Enter Username (without @, or 0 to cancel) > " username
                if [ -z "$username" ]; then echo -e "  ${R}[!] Username cannot be empty.${N}"; sleep 1; continue; fi
                if [ "$username" == "0" ]; then break; fi
                
                rm -f .doppelganger_results.tmp
                trace_username "$username"
                
                if [ -f .doppelganger_results.tmp ]; then
                    mv .doppelganger_results.tmp "doppelganger_${username}.txt"
                    echo -e "  ${G}[+] Results saved to: doppelganger_${username}.txt${N}"
                fi
                
                echo ""
                read -p "  Press Enter to return to Doppelganger menu..."
                break
            done
            ;;
        2)
            while true; do
                echo ""
                read -p "  Enter path to username list file (or 0 to cancel) > " filepath
                [ -z "$filepath" ] && { echo -e "  ${R}[!] Path cannot be empty.${N}"; sleep 1; continue; }
                [ "$filepath" == "0" ] && break
                if [ ! -f "$filepath" ]; then echo -e "  ${R}[!] File not found!${N}"; sleep 2; continue; fi
                
                rm -f .doppelganger_bulk.tmp
                echo -e "\n  ${Y}[*] Processing bulk trace from: ${W}$filepath${N}"
                
                while IFS= read -r uname_line; do
                    [ -z "$uname_line" ] && continue
                    echo -e "\n  ${C}--------------------------------------------------${N}"
                    echo -e "  ${Y}[*] Target: ${W}$uname_line${N}"
                    
                    # Reuse logic trace_username tapi output ke temp bulk
                    for platform_data in "${PLATFORMS[@]}"; do
                        local platform=$(echo "$platform_data" | cut -d':' -f1)
                        local url_prefix=$(echo "$platform_data" | cut -d':' -f2-)
                        local target_url="${url_prefix}${uname_line}"
                        
                        echo -ne "    ${C}[*] Checking $platform...${N} "
                        local status_code=$(command curl -s -L -o /dev/null -w "%{http_code}" -A "Mozilla/5.0" --max-time 5 "$target_url")
                        
                        if [ "$status_code" == "200" ]; then
                            echo -e "${G}[ FOUND ]${N}"
                            echo "$uname_line | $platform | $target_url" >> .doppelganger_bulk.tmp
                        else
                            echo -e "${R}[ NO ]${N}"
                        fi
                    done
                done < "$filepath"
                
                if [ -f .doppelganger_bulk.tmp ]; then
                    mv .doppelganger_bulk.tmp "doppelganger_bulk_results.txt"
                    echo -e "\n  ${G}[+] Bulk complete. Saved to: doppelganger_bulk_results.txt${N}"
                fi
                
                echo ""
                read -p "  Press Enter to return..."
                break
            done
            ;;
        3)
            echo ""
            local_file=$(ls -t doppelganger_*.txt 2>/dev/null | head -n 1)
            if [ -z "$local_file" ]; then echo -e "  ${R}[!] No results file found. Run Trace first.${N}"; sleep 2; continue; fi
            echo -e "  ${G}[+] Latest results: ${W}$(pwd)/$local_file${N}"
            echo -e "  ${Y}[*] Use 'cat $local_file' to view it.${N}"
            echo ""
            read -p "  Press Enter to return..."
            ;;
        0)
            exit 0
            ;;
        *)
            echo -e "\n  ${R}[!] Invalid choice.${N}"; sleep 1
            ;;
    esac
done
