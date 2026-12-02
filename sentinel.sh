#!/usr/bin/env bash
# Modul SENTINEL (OSINT) - Force Scan Mode (No Ping Block)

if [ -f "./bxp_libcore.sh" ]; then source ./bxp_libcore.sh; fi

clean_domain() {
    local raw="$1"
    raw=$(echo "$raw" | sed -e 's|^[^/]*//||')
    raw=$(echo "$raw" | cut -d'/' -f1)
    raw=$(echo "$raw" | tr -d ' ')
    echo "$raw"
}

# --- PORT SCANNER + BANNER GRAB ---
scan_port() {
    local host="$1"; local port="$2"
    if timeout 0.5 bash -c "echo > /dev/tcp/$host/$port" 2>/dev/null; then
        local service="Unknown"
        local banner=""
        
        case "$port" in
            21) service="FTP" ;; 22) service="SSH" ;; 23) service="Telnet" ;;
            25) service="SMTP" ;; 53) service="DNS" ;; 80) service="HTTP" ;;
            110) service="POP3" ;; 443) service="HTTPS" ;; 445) service="SMB" ;;
            3306) service="MySQL" ;; 3389) service="RDP" ;; 8080) service="HTTP-Proxy" ;;
        esac

        if [ "$port" == "80" ] || [ "$port" == "8080" ] || [ "$port" == "443" ]; then
            banner=$(command curl -s -I -m 2 "http://$host:$port" | grep -i "Server:" | head -n 1 | tr -d '\r')
        fi

        echo -e "  ${G}[+] OPEN:${N} Port $port ${C}($service)${N}"
        if [ -n "$banner" ]; then
            echo -e "      ${Y}└─ $banner${N}"
        fi
        
        echo "$port ($service) $banner" >> ".sentinel_results_${host}.tmp"
    fi
}

while true; do
    clear
    bxp_ascii_title "SENTINEL"

    if [ "$(id -u)" -eq 0 ]; then STATUS_TXT="${G}[+] ROOT MODE${N}"; else STATUS_TXT="${R}[!] NON-ROOT MODE${N}"; fi

    echo -e "${C}  ==================================================${N}"
    echo -e "     ${W}SENTINEL RECONNAISSANCE${N}"
    echo -e "     Status: ${STATUS_TXT}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  \033[1;32m[1]\033[0m  ${W}Smart Port Scan (Top Ports + Banner)${N}"
    echo ""
    echo -e "  \033[1;32m[2]\033[0m  ${W}Custom Port Range Scan${N}"
    echo ""
    echo -e "  \033[1;32m[3]\033[0m  ${W}Bulk Scan (From File)${N}"
    echo ""
    echo -e "  \033[1;32m[4]\033[0m  ${W}Export Results to TXT${N}"
    echo ""
    echo -e "  \033[1;31m[0]\033[0m  ${W}Back to OSINT Menu${N}"
    echo ""
    echo -e "${C}  --------------------------------------------------${N}"
    echo ""
    echo -ne "  ${Y}Select option > ${N}"
    read -r choice

    TOP_PORTS=(21 22 23 25 53 80 110 443 445 1433 3306 3389 5432 8080)

    case "$choice" in
        1)
            while true; do
                echo ""; read -p "  Enter target IP/Domain (or 0 to cancel) > " target
                [ -z "$target" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$target" == "0" ] && break
                
                target=$(clean_domain "$target")
                rm -f ".sentinel_results_${target}.tmp"
                
                echo -e "\n  ${Y}[*] Force Scanning Target: ${W}$target${N}"
                echo -e "  ${C}--------------------------------------------------${N}"
                
                # FORCE SCAN: Langsung tembak port, tanpa validasi Ping
                for port in "${TOP_PORTS[@]}"; do scan_port "$target" "$port" & done
                wait
                
                echo -e "  ${C}--------------------------------------------------${N}"
                if [ -f ".sentinel_results_${target}.tmp" ]; then
                    mv ".sentinel_results_${target}.tmp" "sentinel_${target}.txt"
                    echo -e "  ${G}[+] Target is UP! Scan complete.${N}"
                    echo -e "  ${G}[+] Saved to: sentinel_${target}.txt${N}"
                else
                    # Kalo nggak ada port kebuka, cek Ping sekali lagi buat mastiin mati/enggak
                    if ping -c 1 -W 1 "$target" >/dev/null 2>&1; then
                        echo -e "  ${Y}[!] Target is UP (ICMP), but no open ports found.${N}"
                    else
                        echo -e "  ${R}[!] Target is DOWN or unreachable (No ICMP, No Open Ports).${N}"
                    fi
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        2)
            while true; do
                echo ""; read -p "  Enter target IP/Domain (or 0 to cancel) > " target
                [ -z "$target" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$target" == "0" ] && break
                
                target=$(clean_domain "$target")
                
                read -p "  Enter port range (e.g., 1-1000, 80-443) > " port_range
                if [[ ! "$port_range" =~ ^[0-9]+-[0-9]+$ ]]; then
                    echo -e "  ${R}[!] Invalid format. Use hyphen (e.g., 1-1000).${N}"; sleep 2; continue
                fi
                
                start_port=$(echo "$port_range" | cut -d'-' -f1)
                end_port=$(echo "$port_range" | cut -d'-' -f2)
                
                if [ "$start_port" -gt "$end_port" ]; then
                    echo -e "  ${R}[!] Start port must be smaller than end port.${N}"; sleep 2; continue
                fi

                rm -f ".sentinel_results_${target}.tmp"
                
                echo -e "\n  ${Y}[*] Force Scanning Range $start_port-$end_port on $target...${N}"
                echo -e "  ${C}--------------------------------------------------${N}"
                
                for ((p=start_port; p<=end_port; p++)); do
                    scan_port "$target" "$p" &
                done
                wait
                
                echo -e "  ${C}--------------------------------------------------${N}"
                if [ -f ".sentinel_results_${target}.tmp" ]; then
                    mv ".sentinel_results_${target}.tmp" "sentinel_${target}_range_${start_port}-${end_port}.txt"
                    echo -e "  ${G}[+] Target is UP! Scan complete.${N}"
                    echo -e "  ${G}[+] Saved to: sentinel_${target}_range_${start_port}-${end_port}.txt${N}"
                else
                    if ping -c 1 -W 1 "$target" >/dev/null 2>&1; then
                        echo -e "  ${Y}[!] Target is UP (ICMP), but no open ports found in that range.${N}"
                    else
                        echo -e "  ${R}[!] Target is DOWN or unreachable.${N}"
                    fi
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        3)
            while true; do
                echo ""; read -p "  Enter path to IP list file (or 0 to cancel) > " filepath
                [ -z "$filepath" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$filepath" == "0" ] && break
                [ ! -f "$filepath" ] && { echo -e "  ${R}[!] Not found!${N}"; sleep 2; continue; }
                
                rm -f .sentinel_bulk.tmp
                echo -e "\n  ${Y}[*] Processing bulk scan from: ${W}$filepath${N}"
                while IFS= read -r ip_line; do
                    [ -z "$ip_line" ] && continue
                    ip_line=$(clean_domain "$ip_line")
                    echo -e "\n  ${Y}[*] Target: ${W}$ip_line${N}"
                    
                    rm -f ".sentinel_results_${ip_line}.tmp"
                    for port in "${TOP_PORTS[@]}"; do scan_port "$ip_line" "$port" & done
                    wait
                    
                    if [ -f ".sentinel_results_${ip_line}.tmp" ]; then
                        echo "--- $ip_line ---" >> .sentinel_bulk.tmp
                        cat ".sentinel_results_${ip_line}.tmp" >> .sentinel_bulk.tmp
                        rm -f ".sentinel_results_${ip_line}.tmp"
                    fi
                done < "$filepath"
                
                if [ -f .sentinel_bulk.tmp ]; then
                    mv .sentinel_bulk.tmp "sentinel_bulk_results.txt"
                    echo -e "\n  ${G}[+] Bulk complete. Saved to: sentinel_bulk_results.txt${N}"
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        4)
            echo ""; local_file=$(ls -t sentinel_*.txt 2>/dev/null | head -n 1)
            if [ -z "$local_file" ]; then echo -e "  ${R}[!] No results file found.${N}"; sleep 2; continue; fi
            echo -e "  ${G}[+] Latest results: ${W}$(pwd)/$local_file${N}"
            echo -e "  ${Y}[*] Use 'cat $local_file' to view it.${N}"
            echo ""; read -p "  Press Enter to return..."
            ;;
        0) exit 0 ;;
        *) echo -e "\n  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
    esac
done
