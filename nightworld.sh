#!/usr/bin/env bash
# ============================================
#   N I G H T   W O R L D
#   Version: 2.0 (Public)
#   Engine : 7.3 (Standardized Boot Sequence)
#   By bogor x ploit
# ============================================

VERSION="2.0"
MODULE_URL="https://raw.githubusercontent.com/sword764/Nightworld/main"

# --- AUTO-SYNC LIBRARY ---
if [ ! -f "bxp_libcore.sh" ]; then
    echo -e "\033[1;33m[*] Core library not found. Downloading from GitHub...\033[0m"
    curl -sL -o bxp_libcore.sh "${MODULE_URL}/bxp_libcore.sh"
fi
source ./bxp_libcore.sh

# --- LOAD VPN ENVIRONMENT & AUTO-HIJACK CURL (PATCH IJUL) ---
if [ -f "$HOME/.nightworld_vpn_env" ]; then
    source "$HOME/.nightworld_vpn_env"
fi

function curl() {
    if pgrep -x tor >/dev/null 2>&1 || grep -qE "^(TOR|PROXY:)" .vpn_state 2>/dev/null; then
        command curl -x socks5h://127.0.0.1:9050 "$@"
    else
        command curl "$@"
    fi
}
export -f curl
# -----------------------------------------------------------

if ! command -v bxp_ascii_title >/dev/null 2>&1; then
    C='\033[0;36m'; N='\033[0m'
    bxp_ascii_title() { echo -e "${C}=== $1 ===${N}\n"; }
fi

detect_env() {
    OS_NAME="Unknown"; ROOT_STATUS="Unknown"; IS_TERMUX=0
    ARCH=$(uname -m); KERNEL=$(uname -r); DEV_MODEL=$(uname -n)

    if [ -n "$PREFIX" ] && echo "$PREFIX" | grep -qi "com.termux"; then
        OS_NAME="Termux (Android)"; IS_TERMUX=1
        if command -v getprop >/dev/null 2>&1; then
            DEV_MODEL=$(getprop ro.product.model 2>/dev/null); [ -z "$DEV_MODEL" ] && DEV_MODEL="Android Device"
            ANDROID_VER=$(getprop ro.build.version.release 2>/dev/null || echo "Unknown")
            CPU_ABI=$(getprop ro.product.cpu.abi 2>/dev/null || echo "$ARCH")
        fi
    elif [ -f /etc/os-release ]; then
        . /etc/os-release
        case "$ID" in
            kali) OS_NAME="Kali Linux" ;; blackarch) OS_NAME="BlackArch Linux" ;;
            *) OS_NAME="${PRETTY_NAME:-$ID}" ;;
        esac
        DEV_MODEL=$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo "PC Device")
    else
        OS_NAME="$(uname -s) Linux"
    fi

    if [ "$(id -u)" -eq 0 ]; then ROOT_STATUS="Root"; else
        if command -v su >/dev/null 2>&1 && timeout 3 su -c id >/dev/null 2>&1; then ROOT_STATUS="Root (su available)"; else ROOT_STATUS="Non-Root"; fi
    fi
    USER_NAME="$(whoami 2>/dev/null || echo unknown)"
    COLS="$(tput cols 2>/dev/null || echo 80)"
    export OS_NAME ROOT_STATUS IS_TERMUX ARCH KERNEL DEV_MODEL USER_NAME ANDROID_VER CPU_ABI COLS
}

clear_screen() {
    clear
    printf '\033[3J'
}

# --- ASCII MAIN HEADER ---
ascii_mobile() { cat <<'ASCII'
        /\
       /  \
      |    |
      | || |
      | || |
      | || |
   ___|_||_|___
   \    ||     /
    \   ||    /
     \__||__ /
        ||
        ||
     .--||--.
    /   ||   \
   |  _ || _  |
   | / \||/ \ |
   |/  -||-  \|
   |\  _||_  /|
    \  '||'  /
     '. || .'
        ||
        ||
        |/
   NIGHT WORLD
 By bogor x ploit
      v2.0
ASCII
}
ascii_pc() { cat <<'ASCII'
                    /\
                   /   \
                  /     \
                 |       |
                 |   ||  |
                 |   ||  |
                 |   ||  |
    ____________|    ||    |____________
   \          __     ||     __        /
    \   .----'    \  ||  /   `----.  /
     \/            \_||_/           \/
                     ||
         .---.-'     ||     '-.----.
      .-'  /         ||         \     `-.
    .'    /          ||          \      `.
   /     /           ||           \      \
  /     /            ||            \      \
 ;     /         _..-||-.._         \     ;
.     /       .'  .- || -.  `.       \     .
|    /       /    /  ||  \    \       \    |
|---/-------|----|---||----|---|-------\---|
|  /         \    \  ||  /    /         \   |
. /           `.   '-||-'   .'           \ .
;              `.._  ||  _..'             ;
 \                 ` || '                /
  \  /\              ||              /\  /
   `.  `-._          ||          _.-'  .'
     `.    `'--._    ||    _..--'`    .'
       `-.           ||           .-'
          `---.      ||      .---'
                \    ||    /
                 \   ||   /
                  \  ||  /
                   \ || /
                    \||/
                     ||
                     ||
                     ||
                     |/
ASCII
}

show_banner() {
    echo -e "${C}--------------------------------------------------${N}"
    echo -e "${W}  NIGHT WORLD ${C}|${W} By bogor x ploit${N}"
    echo -e "${C}--------------------------------------------------${N}"
    echo -e "${Y}  Version : ${W}v${VERSION}${N}"
    echo -e "${Y}  OS      : ${W}${OS_NAME}${N}"
    echo -e "${Y}  Device  : ${W}${DEV_MODEL}${N}"
    echo -e "${Y}  User    : ${W}${USER_NAME}${N}"
    echo -e "${Y}  Access  : ${W}${ROOT_STATUS}${N}"
    echo -e "${C}--------------------------------------------------${N}"
}

show_menu() {
    echo -e "${G}  # MAIN MENU #${N}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  \033[1;36m[1]\033[0m  \033[1;37mCyber Kill Chain\033[0m"
    echo ""
    echo -e "  \033[1;36m[2]\033[0m  \033[1;37mExploitation\033[0m"
    echo ""
    echo -e "  \033[1;36m[3]\033[0m  \033[1;37mNetscan\033[0m"
    echo ""
    echo -e "  \033[1;36m[4]\033[0m  \033[1;37mOSINT Reconnaissance\033[0m"
    echo ""
    echo -e "  \033[1;36m[5]\033[0m  \033[1;37mUser Guide\033[0m"
    echo ""
    echo -e "  \033[1;36m[6]\033[0m  \033[1;37mVPN / Proxy\033[0m"
    echo ""
    echo -e "  \033[1;31m[0]\033[0m  \033[1;37mExit\033[0m"
    echo ""
    echo -e "${C}  ==================================================${N}"
}

menu_kill_chain() {
    while true; do
        clear_screen
        echo -e "${C}  ==================================================${N}"
        echo -e "${W}    TOOLS HUB ${C}|${W} Cyber Kill Chain${N}"
        echo -e "${C}  ==================================================${N}"
        echo ""
        echo -e "  \033[1;32m[1]\033[0m  \033[1;37mCyber Attack (API/Web)\033[0m"
        echo ""
        echo -e "  \033[1;32m[2]\033[0m  \033[1;37mPhising (Credential Harvester)\033[0m"
        echo ""
        echo -e "  \033[1;31m[3]\033[0m  \033[1;37mBack to Main Menu\033[0m"
        echo ""
        echo -e "${C}  --------------------------------------------------${N}"
        echo ""
        echo -ne "  ${Y}Select menu > ${N}"
        read -r kc_choice

        case "$kc_choice" in
            1) run_tool "CYBER ATTACK" "cyber_attack.sh" ;;
            2) run_tool "PHISING" "phising.sh" ;;
            3) return ;;
            *) echo -e "  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
        esac
    done
}

menu_netscan() {
    while true; do
        clear_screen
        echo -e "${C}  ==================================================${N}"
        echo -e "${W}    TOOLS HUB ${C}|${W} Netscan (Wi-Fi)${N}"
        echo -e "${C}  ==================================================${N}"
        echo ""
        echo -e "  \033[1;32m[1]\033[0m  \033[1;37mExhume Disguise\033[0m"
        echo ""
        echo -e "  \033[1;32m[2]\033[0m  \033[1;37mChoke The Hunters\033[0m"
        echo ""
        echo -e "  \033[1;32m[3]\033[0m  \033[1;37mReclaim Catch In Mid-Air\033[0m"
        echo ""
        echo -e "  \033[1;32m[4]\033[0m  \033[1;37mOuija Magnifying Glass\033[0m"
        echo ""
        echo -e "  \033[1;31m[5]\033[0m  \033[1;37mBack to Main Menu\033[0m"
        echo ""
        echo -e "${C}  --------------------------------------------------${N}"
        echo ""
        echo -ne "  ${Y}Select menu > ${N}"
        read -r ns_choice

        case "$ns_choice" in
            1) run_tool "EXHUME DISGUISE" "exhume_disguise.sh" ;;
            2) run_tool "CHOKE THE HUNTERS" "choke_hunters.sh" ;;
            3) run_tool "RECLAIM CATCH" "reclaim_catch.sh" ;;
            4) run_tool "OUIJA MAGNIFYING" "ouija_magnifying.sh" ;;
            5) return ;;
            *) echo -e "  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
        esac
    done
}

menu_exploit() {
    while true; do
        clear_screen
        echo -e "${C}  ==================================================${N}"
        echo -e "${W}    TOOLS HUB ${C}|${W} Exploitation${N}"
        echo -e "${C}  ==================================================${N}"
        echo ""
        echo -e "  \033[1;32m[1]\033[0m  \033[1;37mNYCTOPHOBIA\033[0m"
        echo ""
        echo -e "  \033[1;32m[2]\033[0m  \033[1;37mSLEEP PARALYSIS\033[0m"
        echo ""
        echo -e "  \033[1;32m[3]\033[0m  \033[1;37mNOCTURNAL DECAY\033[0m"
        echo ""
        echo -e "  \033[1;31m[4]\033[0m  \033[1;37mBack to Main Menu\033[0m"
        echo ""
        echo -e "${C}  --------------------------------------------------${N}"
        echo ""
        echo -ne "  ${Y}Select menu > ${N}"
        read -r sub_pilihan

        case "$sub_pilihan" in
            1) run_tool "NYCTOPHOBIA" "nyctophobia.sh" ;;
            2) run_tool "SLEEP PARALYSIS" "sleep_paralysis.sh" ;;
            3) run_tool "NOCTURNAL DECAY" "nocturnal_decay.sh" ;;
            4) return ;;
            *) echo -e "  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
        esac
    done
}

# ==========================================
# --- OSINT MENU (11 TOOLS) ---
# ==========================================
menu_osint() {
    while true; do
        clear_screen
        echo -e "${C}  ==================================================${N}"
        echo -e "${W}    TOOLS HUB ${C}|${W} OSINT Reconnaissance${N}"
        echo -e "${C}  ==================================================${N}"
        echo ""
        echo -e "  \033[1;32m[01]\033[0m  \033[1;37mShadow Lineage\033[0m"
        echo ""
        echo -e "  \033[1;32m[02]\033[0m  \033[1;37mPulse Check\033[0m"
        echo ""
        echo -e "  \033[1;32m[03]\033[0m  \033[1;37mBloodhound\033[0m"
        echo ""
        echo -e "  \033[1;32m[04]\033[0m  \033[1;37mDoppelganger\033[0m"
        echo ""
        echo -e "  \033[1;32m[05]\033[0m  \033[1;37mAutopsy\033[0m"
        echo ""
        echo -e "  \033[1;32m[06]\033[0m  \033[1;37mAnatomy\033[0m"
        echo ""
        echo -e "  \033[1;32m[07]\033[0m  \033[1;37mNecromancy\033[0m"
        echo ""
        echo -e "  \033[1;32m[08]\033[0m  \033[1;37mWhisper\033[0m"
        echo ""
        echo -e "  \033[1;32m[09]\033[0m  \033[1;37mSoul Seeker\033[0m"
        echo ""
        echo -e "  \033[1;32m[10]\033[0m  \033[1;37mSeal Inspection\033[0m"
        echo ""
        echo -e "  \033[1;32m[11]\033[0m  \033[1;37mSentinel\033[0m"
        echo ""
        echo -e "  \033[1;31m[00]\033[0m  \033[1;37mBack to Main Menu\033[0m"
        echo ""
        echo -e "${C}  --------------------------------------------------${N}"
        echo ""
        echo -ne "  ${Y}Select menu > ${N}"
        read -r osint_choice

        case "$osint_choice" in
            1|01) run_tool "SHADOW LINEAGE" "shadow_lineage.sh" ;;
            2|02) run_tool "PULSE CHECK" "pulse_check.sh" ;;
            3|03) run_tool "BLOODHOUND" "bloodhound.sh" ;;
            4|04) run_tool "DOPPELGANGER" "doppelganger.sh" ;;
            5|05) run_tool "AUTOPSY" "autopsy.sh" ;;
            6|06) run_tool "ANATOMY" "anatomy.sh" ;;
            7|07) run_tool "NECROMANCY" "necromancy.sh" ;;
            8|08) run_tool "WHISPER" "whisper.sh" ;;
            9|09) run_tool "SOUL SEEKER" "soul_seeker.sh" ;;
            10)   run_tool "SEAL INSPECTION" "seal_inspection.sh" ;;
            11)   run_tool "SENTINEL" "sentinel.sh" ;;
            0|00) return ;;
            *) echo -e "  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
        esac
    done
}

# --- FUNGSI RUN TOOL ---
run_tool() {
    TOOL_NAME="$1"; FILE_NAME="$2"; MARKER_FILE=".${FILE_NAME}.installed"
    local INSTALL_MODE=0 # 0 = Sync (Lama), 1 = Install (Baru)
    
    clear_screen
    bxp_ascii_title "$TOOL_NAME"
    echo -e "${C}  ==================================================${N}"
    
    if [ -f "$MARKER_FILE" ]; then
        # User Lama (Udah Pernah Download)
        echo -e "  ${G}[+] Module $TOOL_NAME is already installed. Booting up...${N}"
        sleep 1
        INSTALL_MODE=0
    else
        # User Baru (Belum Pernah Download) - Munculin Pertanyaan
        echo -ne "  ${Y}[?] Do you want to install $TOOL_NAME module? (Y/N) > ${N}"
        read -r confirm
        if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
            echo -e "  ${R}[-] Installation aborted.${N}"; sleep 1.5; return
        fi

        # Simulasi download
        if [ ! -f "$FILE_NAME" ]; then
            echo -e "\n  ${G}[*] Downloading module from GitHub Server...${N}"
            # (Kalo file beneran ada di GitHub, curl di bawah bakal ngedownload)
            # curl -fsSL --max-time 30 --retry 3 -o "$FILE_NAME" "${MODULE_URL}/${FILE_NAME}" 
            sleep 1
        fi
        touch "$MARKER_FILE"
        INSTALL_MODE=1
    fi

    # --- ANIMASI LOADING BAR ---
    echo ""
    echo -ne "  Installing... ["
    for i in {1..20}; do
        echo -ne "${W}=${N}"
        sleep 0.05
    done
    echo -e "] 100%"
    echo ""
    sleep 0.5

    # Panggil boot sequence dengan ngirim parameter INSTALL_MODE (1 = baru, 0 = lama)
    bxp_boot_sequence "$TOOL_NAME" "$INSTALL_MODE"
    
    echo ""
    chmod +x "$FILE_NAME" 2>/dev/null
    
    # JALANKAN MODUL
    if [ -f "$FILE_NAME" ]; then
        bash "$FILE_NAME"
    else
        echo -e "\n  ${R}[!] Module $FILE_NAME not found locally or on GitHub.${N}"
        sleep 2
    fi
    MODULE_EXIT=$?
    
    if [ "$MODULE_EXIT" -ne 0 ] && [ "$MODULE_EXIT" -ne 0 ]; then
        echo -e "\n  ${R}[!] Module exited with error code: $MODULE_EXIT${N}"
    fi
    
    echo ""
    read -p "  Press Enter to return to menu..."
}

user_guide() {
    clear_screen
    echo -e "${C}  ==================================================${N}"
    echo -e "${W}               USER GUIDE / MANUAL${N}"
    echo -e "${W}               NIGHT WORLD v${VERSION}${N}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  ${Y}[1] INSTALLATION PROCESS${N}"
    echo -e "    - Select a category (Cyber / Exploit / Netscan / OSINT)."
    echo -e "    - Choose the desired module."
    echo -e "    - Type 'Y' when prompted to install (only required once)."
    echo -e "    - Wait for the installation process to complete."
    echo ""
    echo -e "  ${Y}[2] USING THE LISTENERS${N}"
    echo -e "    - For Session Hooks (NYCTOPHOBIA), the listener port is 2010."
    echo -e "    - For Session Bridges (SLEEP PARALYSIS), the listener port is 2015."
    echo -e "    - Ensure these ports are not used by other applications."
    echo ""
    echo -e "  ${Y}[3] OSINT RECONNAISSANCE${N}"
    echo -e "    - The OSINT module is designed for Open Source Intelligence."
    echo -e "    - Gather information about targets using public data."
    echo -e "    - Stay tuned for upcoming OSINT tools in the next update."
    echo ""
    echo -e "  ${Y}[4] TIPS & TRICKS${N}"
    echo -e "    - Use a VPN/Proxy to secure your connection."
    echo -e "    - Do not close the terminal while a listener is running."
    echo -e "    - Press CTRL+C to stop the listener safely."
    echo ""
    echo -e "${C}  ==================================================${N}"
    echo -e "  ${R}\"The quieter you become, the more you are able to hear.\"${N}"
    echo -e "  ${C}                     - Kali Linux${N}"
    echo ""
    read -p "  Press Enter to return to main menu..."
}

menu_vpn_entry() {
    if [ ! -f "vpn_module.py" ] && [ ! -f "vpn_module.sh" ]; then
        echo -e "${C}[*] Downloading VPN module...${N}"
        curl -sL -o vpn_module.py "${MODULE_URL}/vpn_module.py"
        curl -sL -o vpn_module.sh "${MODULE_URL}/vpn_module.sh"
    fi

    if command -v python3 >/dev/null 2>&1 && [ -f "vpn_module.py" ]; then
        python3 vpn_module.py
    elif [ -f "vpn_module.sh" ]; then
        bash vpn_module.sh
    else
        echo -e "${R}[!] Failed to load VPN module.${N}"
        sleep 2
    fi
}

main() {
    detect_env
    while true; do
        clear_screen
        if [ "$IS_TERMUX" -eq 1 ]; then echo -e "${B}"; ascii_mobile; echo -e "${N}"
        else echo -e "${B}"; ascii_pc; echo -e "${N}"; fi
        show_banner
        show_menu
        echo -ne "  ${Y}Select menu > ${N}"
        read -r pilihan

        case "$pilihan" in
            1) menu_kill_chain ;;
            2) menu_exploit ;;
            3) menu_netscan ;;
            4) menu_osint ;;
            5) user_guide ;;
            6) menu_vpn_entry ;;
            0) echo -e "  ${G}Exiting NIGHT WORLD...${N}"; exit 0 ;;
            *) echo -e "  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
        esac
    done
}

main
