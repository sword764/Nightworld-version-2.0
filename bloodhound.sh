#!/usr/bin/env bash
# Modul BLOODHOUND (OSINT) - Native IP Geolocator (Strict Validation)

if [ -f "./bxp_libcore.sh" ]; then source ./bxp_libcore.sh; fi

clean_domain() {
    local raw="$1"
    raw=$(echo "$raw" | sed -e 's|^[^/]*//||')
    raw=$(echo "$raw" | cut -d'/' -f1)
    raw=$(echo "$raw" | tr -d ' ')
    echo "$raw"
}

# Validasi apakah formatnya IP Address (IPv4)
is_ip() {
    local ip="$1"
    if [[ "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        return 0
    else
        return 1
    fi
}

# Validasi apakah formatnya Domain (punya titik & TLD)
is_domain() {
    local dom="$1"
    if [[ "$dom" =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        return 0
    else
        return 1
    fi
}

trace_ip() {
    local target="$1"
    
    # Deteksi IP Private
    if [[ "$target" =~ ^(127\.|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.) ]]; then
        echo -e "\n  ${R}[!] Private IP Detected: ${W}$target${N}"
        echo -e "  ${Y}[*] API Geolocation cannot trace local network IPs.${N}"
        echo -e "  ${C}[*] Please use ${W}SENTINEL${C} to scan local network devices.${N}"
        return 1
    fi

    echo -e "\n  ${Y}[*] Tracing target: ${W}$target${N}"
    echo -e "  ${C}--------------------------------------------------${N}"
    
    local ip="N/A"; local country="N/A"; local city="N/A"; local org="N/A"; local loc="N/A"; local success=0

    echo -ne "  ${Y}[*] Ping Test to ipwho.is...${N}"
    if ping -c 1 -W 3 ipwho.is >/dev/null 2>&1; then echo -e " ${G}[ OK ]${N}"; else echo -e " ${R}[ FAIL ]${N}"; return 1; fi

    echo -ne "  ${Y}[*] Querying ipwho.is...${N}"
    local json1=$(command curl -s -A "Mozilla/5.0" "https://ipwho.is/$target" 2>&1)
    if echo "$json1" | jq -e '.success == true' >/dev/null 2>&1; then
        echo -e " ${G}[ OK ]${N}"
        ip=$(echo "$json1" | jq -r '.ip'); country=$(echo "$json1" | jq -r '.country'); city=$(echo "$json1" | jq -r '.city')
        org=$(echo "$json1" | jq -r '.connection.isp'); loc="$(echo "$json1" | jq -r '.latitude'), $(echo "$json1" | jq -r '.longitude')"
        success=1
    else echo -e " ${R}[ FAIL ]${N}"; fi

    if [ "$success" -eq 0 ]; then
        echo -ne "  ${Y}[*] Querying ip-api.com...${N}"
        local json2=$(command curl -s -A "Mozilla/5.0" "http://ip-api.com/json/$target" 2>&1)
        if echo "$json2" | jq -e '.status == "success"' >/dev/null 2>&1; then
            echo -e " ${G}[ OK ]${N}"
            ip=$(echo "$json2" | jq -r '.query'); country=$(echo "$json2" | jq -r '.country'); city=$(echo "$json2" | jq -r '.city')
            org=$(echo "$json2" | jq -r '.isp'); loc="$(echo "$json2" | jq -r '.lat'), $(echo "$json2" | jq -r '.lon')"
            success=1
        else echo -e " ${R}[ FAIL ]${N}"; fi
    fi

    echo -e "  ${C}--------------------------------------------------${N}"
    if [ "$success" -eq 1 ]; then
        echo -e "  ${G}[+] IP Address :${N} ${W}$ip${N}"
        echo -e "  ${G}[+] Country    :${N} ${W}$country${N}"
        echo -e "  ${G}[+] City       :${N} ${W}$city${N}"
        echo -e "  ${G}[+] ISP/Org    :${N} ${W}$org${N}"
        echo -e "  ${G}[+] Coordinates:${N} ${W}$loc${N}"
        echo "$target | $ip | $country | $city | $org | $loc" >> .bloodhound_results.tmp
    else
        echo -e "  ${R}[!] All APIs failed. Check connection.${N}"
    fi
    echo -e "  ${C}--------------------------------------------------${N}"
}

while true; do
    clear; bxp_ascii_title "BLOODHOUND"
    if [ "$(id -u)" -eq 0 ]; then STATUS_TXT="${G}[+] ROOT MODE${N}"; else STATUS_TXT="${R}[!] NON-ROOT MODE${N}"; fi

    echo -e "${C}  ==================================================${N}"
    echo -e "     ${W}BLOODHOUND RECONNAISSANCE${N}"
    echo -e "     Status: ${STATUS_TXT}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  \033[1;32m[1]\033[0m  ${W}Trace IP Location${N}"
    echo ""
    echo -e "  \033[1;32m[2]\033[0m  ${W}Trace Domain Location${N}"
    echo ""
    echo -e "  \033[1;32m[3]\033[0m  ${W}Bulk IP Scan (From File)${N}"
    echo ""
    echo -e "  \033[1;32m[4]\033[0m  ${W}Export Results to TXT${N}"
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
                echo ""; read -p "  Enter IP Address (e.g., 8.8.8.8, or 0 to cancel) > " target
                [ -z "$target" ] && { echo -e "  ${R}[!] Input empty.${N}"; sleep 1; continue; }
                [ "$target" == "0" ] && break
                
                # VALIDASI KHUSUS IP
                if ! is_ip "$target"; then
                    echo -e "  ${R}[!] Invalid Input. Please enter a valid IP Address (not a domain).${N}"
                    sleep 2
                    continue
                fi

                rm -f .bloodhound_results.tmp
                trace_ip "$target"
                
                if [ -f .bloodhound_results.tmp ]; then
                    mv .bloodhound_results.tmp "bloodhound_${target}.txt"
                    echo -e "  ${G}[+] Results saved to: bloodhound_${target}.txt${N}"
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        2)
            while true; do
                echo ""; read -p "  Enter Domain Name (e.g., google.com, or 0 to cancel) > " target
                [ -z "$target" ] && { echo -e "  ${R}[!] Input empty.${N}"; sleep 1; continue; }
                [ "$target" == "0" ] && break
                
                target=$(clean_domain "$target")
                
                # VALIDASI KHUSUS DOMAIN
                if ! is_domain "$target"; then
                    echo -e "  ${R}[!] Invalid Input. Please enter a valid Domain (not an IP).${N}"
                    sleep 2
                    continue
                fi

                rm -f .bloodhound_results.tmp
                trace_ip "$target"
                
                if [ -f .bloodhound_results.tmp ]; then
                    mv .bloodhound_results.tmp "bloodhound_${target}.txt"
                    echo -e "  ${G}[+] Results saved to: bloodhound_${target}.txt${N}"
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        3)
            while true; do
                echo ""; read -p "  Enter path to IP list (or 0 to cancel) > " filepath
                [ -z "$filepath" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$filepath" == "0" ] && break
                [ ! -f "$filepath" ] && { echo -e "  ${R}[!] Not found!${N}"; sleep 2; continue; }
                rm -f .bloodhound_results.tmp
                echo -e "\n  ${Y}[*] Processing bulk scan...${N}"
                while IFS= read -r ip_line; do
                    [ -z "$ip_line" ] && continue
                    if ! is_ip "$ip_line"; then
                        echo -e "  ${Y}[*] Skipping invalid IP: $ip_line${N}"
                        continue
                    fi
                    trace_ip "$ip_line"
                done < "$filepath"
                
                if [ -f .bloodhound_results.tmp ]; then
                    mv .bloodhound_results.tmp "bloodhound_bulk_results.txt"
                    echo -e "  ${G}[+] Saved to: bloodhound_bulk_results.txt${N}"
                fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        4)
            echo ""; local_file=$(ls -t bloodhound_*.txt 2>/dev/null | head -n 1)
            [ -z "$local_file" ] && { echo -e "  ${R}[!] No results.${N}"; sleep 2; continue; }
            echo -e "  ${G}[+] Latest: ${W}$(pwd)/$local_file${N}"; echo ""; read -p "  Press Enter to return..."
            ;;
        0) exit 0 ;;
        *) echo -e "\n  ${R}[!] Invalid.${N}"; sleep 1 ;;
    esac
done
