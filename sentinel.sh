#!/usr/bin/env bash
# Modul SENTINEL (OSINT) - Smart Port Scanner (Ping Bypass)

if [ -f "./bxp_libcore.sh" ]; then source ./bxp_libcore.sh; fi

clean_domain() {
    local raw="$1"
    raw=$(echo "$raw" | sed -e 's|^[^/]*//||')
    raw=$(echo "$raw" | cut -d'/' -f1)
    raw=$(echo "$raw" | tr -d ' ')
    echo "$raw"
}

# Fungsi pengecekan TCP (Bypass ICMP)
check_tcp_alive() {
    local host="$1"
    # Cek port 80 (HTTP) atau 443 (HTTPS)
    if timeout 1 bash -c "echo > /dev/tcp/$host/80" 2>/dev/null || \
       timeout 1 bash -c "echo > /dev/tcp/$host/443" 2>/dev/null; then
        return 0
    else
        return 1
    fi
}

# Fungsi cek port native + Multithreading
scan_port() {
    local host="$1"; local port="$2"
    if timeout 0.5 bash -c "echo > /dev/tcp/$host/$port" 2>/dev/null; then
        local service="Unknown"
        case "$port" in
            21) service="FTP" ;; 22) service="SSH" ;; 23) service="Telnet" ;;
            25) service="SMTP" ;; 53) service="DNS" ;; 80) service="HTTP" ;;
            110) service="POP3" ;; 443) service="HTTPS" ;; 445) service="SMB" ;;
            3306) service="MySQL" ;; 3389) service="RDP" ;; 8080) service="HTTP-Proxy" ;;
        esac
        echo -e "  ${G}[+] OPEN:${N} Port $port ${C}($service)${N}"
        echo "$port ($service)" >> ".sentinel_results_${host}.tmp"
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
    echo -e "  \033[1;32m[1]\033[0m  ${W}Smart Port Scan (Local & Public)${N}"
    echo ""
    echo -e "  \033[1;32m[2]\033[0m  ${W}Banner Grab & Service Detect${N}"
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
        1|2)
            while true; do
                echo ""
                read -p "  Enter target IP/Domain (or 0 to cancel) > " target
                if [ -z "$target" ]; then echo -e "  ${R}[!] Target cannot be empty.${N}"; sleep 1; continue; fi
                if [ "$target" == "0" ]; then break; fi
                
                target=$(clean_domain "$target")
                rm -f ".sentinel_results_${target}.tmp"
                
                echo -e "\n  ${Y}[*] Verifying target connectivity...${N}"
                
                # LOGIC PING BYPASS
                if ping -c 1 -W 1 "$target" >/dev/null 2>&1; then
                    echo -e "  ${G}[+] Target is UP (ICMP Response).${N}"
                elif check_tcp_alive "$target"; then
                    echo -e "  ${Y}[!] ICMP Blocked, but Target is UP (TCP Response).${N}"
                else
                    echo -e "  ${R}[!] Target is DOWN or unreachable (No ICMP/TCP response).${N}"
                    echo ""
                    read -p "  Press Enter to return..."
                    break
                fi

                echo -e "\n  ${Y}[*] Scanning $target (Top Ports)...${N}"
                echo -e "  ${C}--------------------------------------------------${N}"
                
                # MULTITHREADING
                for port in "${TOP_PORTS[@]}"; do
                    scan_port "$target" "$port" &
                done
                wait # Tungguin semua background process kelar
                
                echo -e "  ${C}--------------------------------------------------${N}"
                if [ -f ".sentinel_results_${target}.tmp" ]; then
                    mv ".sentinel_results_${target}.tmp" "sentinel_${target}.txt"
                    echo -e "  ${G}[+] Scan complete. Saved to: sentinel_${target}.txt${N}"
                else
                    echo -e "  ${R}[-] Scan complete. No open ports found.${N}"
                fi
                
                echo ""
                read -p "  Press Enter to return to Sentinel menu..."
                break
            done
            ;;
        3)
            while true; do
                echo ""
                read -p "  Enter path to IP list file (or 0 to cancel) > " filepath
                [ -z "$filepath" ] && { echo -e "  ${R}[!] Path cannot be empty.${N}"; sleep 1; continue; }
                [ "$filepath" == "0" ] && break
                if [ ! -f "$filepath" ]; then echo -e "  ${R}[!] File not found!${N}"; sleep 2; continue; fi
                
                rm -f .sentinel_bulk.tmp
                echo -e "\n  ${Y}[*] Processing bulk scan from: ${W}$filepath${N}"
                while IFS= read -r ip_line; do
                    [ -z "$ip_line" ] && continue
                    ip_line=$(clean_domain "$ip_line")
                    echo -e "\n  ${Y}[*] Target: ${W}$ip_line${N}"
                    
                    if ! ping -c 1 -W 1 "$ip_line" >/dev/null 2>&1 && ! check_tcp_alive "$ip_line"; then
                        echo -e "  ${R}[-] Target DOWN. Skipping.${N}"
                        continue
                    fi
                    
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
                echo ""
                read -p "  Press Enter to return..."
                break
            done
            ;;
        4)
            echo ""
            local_file=$(ls -t sentinel_*.txt 2>/dev/null | head -n 1)
            if [ -z "$local_file" ]; then echo -e "  ${R}[!] No results file found.${N}"; sleep 2; continue; fi
            echo -e "  ${G}[+] Latest results: ${W}$(pwd)/$local_file${N}"
            echo -e "  ${Y}[*] Use 'cat $local_file' to view it.${N}"
            echo ""
            read -p "  Press Enter to return..."
            ;;
        0) exit 0 ;;
        *) echo -e "\n  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
    esac
done
