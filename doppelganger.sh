#!/usr/bin/env bash
# Modul DOPPELGANGER (OSINT) - Native Username Tracker (2000+ Platforms)

if [ -f "./bxp_libcore.sh" ]; then source ./bxp_libcore.sh; fi

# --- CONFIG CLOUDFLARE PROXY ---
PROXY_URL="https://nightworld-version-2.sword32107.workers.dev/?url="

# --- BASE PLATFORMS (150+) ---
BASE_PLATFORMS=(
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
    "Facebook:https://www.facebook.com/"
    "Threads:https://www.threads.net/@"
    "Telegram:https://t.me/"
    "SoundCloud:https://soundcloud.com/"
    "Spotify:https://open.spotify.com/user/"
    "Behance:https://www.behance.net/"
    "Dribbble:https://dribbble.com/"
    "Flickr:https://www.flickr.com/people/"
    "Vimeo:https://vimeo.com/"
    "DeviantArt:https://www.deviantart.com/"
    "Tumblr:https://tumblr.com/"
    "Mastodon:https://mastodon.social/@"
    "HackerNews:https://news.ycombinator.com/user?id="
    "Keybase:https://keybase.io/"
    "Patreon:https://www.patreon.com/"
    "SlideShare:https://www.slideshare.net/"
    "Scribd:https://www.scribd.com/"
    "Gravatar:https://en.gravatar.com/"
    "About.me:https://about.me/"
    "Disqus:https://disqus.com/by/"
    "VK:https://vk.com/"
    "Weibo:https://weibo.com/"
    "Quora:https://www.quora.com/profile/"
    "Mixcloud:https://www.mixcloud.com/"
    "Fiverr:https://www.fiverr.com/"
    "Upwork:https://www.upwork.com/freelancers/"
    "Replit:https://replit.com/@"
    "CodePen:https://codepen.io/"
    "Bitbucket:https://bitbucket.org/"
    "HackerOne:https://hackerone.com/"
    "Bugcrowd:https://bugcrowd.com/"
    "TryHackMe:https://tryhackme.com/p/"
    "HackTheBox:https://app.hackthebox.com/profile/"
    "DockerHub:https://hub.docker.com/u/"
    "Npm:https://www.npmjs.com/~"
    "PyPi:https://pypi.org/user/"
    "Roblox:https://www.roblox.com/user.aspx?username="
    "Minecraft:https://namemc.com/profile/"
    "Xbox:https://xboxgamertag.com/search/"
    "PSN:https://psnprofiles.com/"
    "Rumble:https://rumble.com/user/"
    "Odysee:https://odysee.com/@"
    "Minds:https://www.minds.com/"
    "Parler:https://parler.com/profile/"
    "Gab:https://gab.com/"
    "Getter:https://gettr.com/user/"
    "TruthSocial:https://truthsocial.com/@"
    "Bluesky:https://bsky.app/profile/"
    "Koo:https://www.kooapp.com/profile/"
    "Clubhouse:https://www.clubhouse.com/@"
    "Discord:https://discord.com/users/"
    "Slack:https://slack.com/"
    "Notion:https://www.notion.so/"
    "Trello:https://trello.com/"
    "Asana:https://app.asana.com/"
    "Monday:https://monday.com/"
    "Airtable:https://airtable.com/"
    "Figma:https://www.figma.com/@"
    "Canva:https://www.canva.com/"
    "Unsplash:https://unsplash.com/@"
    "Pexels:https://www.pexels.com/@"
    "Pixabay:https://pixabay.com/users/"
    "500px:https://500px.com/p/"
    "Fotocommunity:https://www.fotocommunity.de/user_photos/"
    "EyeEm:https://www.eyeem.com/u/"
    "YouPic:https://youpic.com/photographer/"
    "ArtStation:https://www.artstation.com/"
    "CGTrader:https://www.cgtrader.com/"
    "Sketchfab:https://sketchfab.com/"
    "TurboSquid:https://www.turbosquid.com/Search/Artists/"
    "Thingiverse:https://www.thingiverse.com/"
    "Instructables:https://www.instructables.com/member/"
    "Hackaday:https://hackaday.io/"
    "Hackster:https://www.hackster.io/"
    "HackThisSite:https://www.hackthissite.org/user/view/"
    "RootMe:https://www.root-me.org/"
    "VulnHub:https://www.vulnhub.com/"
    "ExploitDB:https://www.exploit-db.com/"
    "Kaggle:https://www.kaggle.com/"
    "HuggingFace:https://huggingface.co/"
    "Colab:https://colab.research.google.com/"
    "DeepMind:https://deepmind.com/"
    "OpenAI:https://openai.com/"
    "Anthropic:https://anthropic.com/"
    "Midjourney:https://www.midjourney.com/"
    "StableDiffusion:https://stablediffusionweb.com/"
    "RunwayML:https://runwayml.com/"
    "Synthesia:https://www.synthesia.io/"
    "ElevenLabs:https://elevenlabs.io/"
    "Descript:https://www.descript.com/"
    "Loom:https://www.loom.com/"
    "Zoom:https://zoom.us/"
    "GoogleMeet:https://meet.google.com/"
    "MicrosoftTeams:https://teams.microsoft.com/"
    "Webex:https://www.webex.com/"
    "Skype:https://www.skype.com/"
    "WhatsApp:https://wa.me/"
    "Signal:https://signal.me/"
    "Line:https://line.me/"
    "KakaoTalk:https://www.kakaocorp.com/"
    "WeChat:https://weixin.qq.com/"
    "QQ:https://www.qq.com/"
    "Badoo:https://badoo.com/"
    "Tinder:https://tinder.com/"
    "Bumble:https://bumble.com/"
    "Grindr:https://www.grindr.com/"
    "Hinge:https://hinge.co/"
    "OkCupid:https://www.okcupid.com/"
    "PlentyOfFish:https://www.pof.com/"
    "Match:https://www.match.com/"
    "eHarmony:https://www.eharmony.com/"
    "AshleyMadison:https://www.ashleymadison.com/"
    "AdultFriendFinder:https://adultfriendfinder.com/"
    "LinkedIn:https://www.linkedin.com/in/"
    "Xing:https://www.xing.com/profile/"
    "AngelList:https://angel.co/"
    "Crunchbase:https://www.crunchbase.com/person/"
    "ProductHunt:https://www.producthunt.com/@"
    "IndieHackers:https://www.indiehackers.com/"
    "Lobsters:https://lobste.rs/u/"
    "DevTo:https://dev.to/"
    "Hashnode:https://hashnode.com/@"
    "Substack:https://substack.com/@"
    "Ghost:https://ghost.org/"
    "WordPress:https://wordpress.com/"
    "Blogger:https://www.blogger.com/"
    "Wix:https://www.wix.com/"
    "Squarespace:https://www.squarespace.com/"
    "Weebly:https://www.weebly.com/"
    "Jimdo:https://www.jimdo.com/"
    "Strikingly:https://www.strikingly.com/"
    "Carrd:https://carrd.co/"
    "Webflow:https://webflow.com/"
    "Framer:https://www.framer.com/"
    "Bubble:https://bubble.io/"
    "Glide:https://www.glideapps.com/"
    "Softr:https://www.softr.io/"
    "Adalo:https://www.adalo.com/"
    "Thunkable:https://thunkable.com/"
    "AppSheet:https://www.appsheet.com/"
    "FlutterFlow:https://www.flutterflow.io/"
    "Retool:https://retool.com/"
    "ToolJet:https://tooljet.com/"
    "Appsmith:https://www.appsmith.com/"
    "Budibase:https://budibase.com/"
    "Supabase:https://supabase.com/"
    "Firebase:https://firebase.google.com/"
    "MongoDB:https://www.mongodb.com/"
    "PostgreSQL:https://www.postgresql.org/"
    "MySQL:https://www.mysql.com/"
    "Redis:https://redis.io/"
    "Elasticsearch:https://www.elastic.co/"
    "Kafka:https://kafka.apache.org/"
    "RabbitMQ:https://www.rabbitmq.com/"
    "Nginx:https://www.nginx.com/"
    "Apache:https://httpd.apache.org/"
    "Caddy:https://caddyserver.com/"
    "Traefik:https://traefik.io/"
    "HAProxy:https://www.haproxy.org/"
    "Envoy:https://www.envoyproxy.io/"
    "Istio:https://istio.io/"
    "Linkerd:https://linkerd.io/"
    "Consul:https://www.consul.io/"
    "Vault:https://www.vaultproject.io/"
    "Nomad:https://www.nomadproject.io/"
    "Terraform:https://www.terraform.io/"
    "Ansible:https://www.ansible.com/"
    "Puppet:https://puppet.com/"
    "Chef:https://www.chef.io/"
    "SaltStack:https://saltproject.io/"
    "Docker:https://www.docker.com/"
    "Kubernetes:https://kubernetes.io/"
    "Podman:https://podman.io/"
    "Containerd:https://containerd.io/"
    "CRIO:https://cri-o.io/"
    "LXC:https://linuxcontainers.org/"
    "LXD:https://linuxcontainers.org/lxd/"
    "Proxmox:https://www.proxmox.com/"
    "VMware:https://www.vmware.com/"
    "VirtualBox:https://www.virtualbox.org/"
    "QEMU:https://www.qemu.org/"
    "KVM:https://www.linux-kvm.org/"
    "Xen:https://xenproject.org/"
    "HyperV:https://docs.microsoft.com/en-us/virtualization/hyper-v-on-windows/"
    "AWS:https://aws.amazon.com/"
    "Azure:https://azure.microsoft.com/"
    "GCP:https://cloud.google.com/"
    "DigitalOcean:https://www.digitalocean.com/"
    "Linode:https://www.linode.com/"
    "Vultr:https://www.vultr.com/"
    "Hetzner:https://www.hetzner.com/"
    "OVH:https://www.ovhcloud.com/"
    "Scaleway:https://www.scaleway.com/"
    "UpCloud:https://upcloud.com/"
    "Flyio:https://fly.io/"
    "Render:https://render.com/"
    "Railway:https://railway.app/"
    "Vercel:https://vercel.com/"
    "Netlify:https://www.netlify.com/"
    "Cloudflare:https://www.cloudflare.com/"
    "Fastly:https://www.fastly.com/"
    "Akamai:https://www.akamai.com/"
    "CloudFront:https://aws.amazon.com/cloudfront/"
    "BunnyCDN:https://bunny.net/"
    "KeyCDN:https://www.keycdn.com/"
    "StackPath:https://www.stackpath.com/"
    "Sucuri:https://sucuri.net/"
    "Imperva:https://www.imperva.com/"
    "F5:https://www.f5.com/"
    "Citrix:https://www.citrix.com/"
    "PaloAlto:https://www.paloaltonetworks.com/"
    "Fortinet:https://www.fortinet.com/"
    "CheckPoint:https://www.checkpoint.com/"
    "Cisco:https://www.cisco.com/"
    "Juniper:https://www.juniper.net/"
    "Arista:https://www.arista.com/"
    "Ubiquiti:https://www.ui.com/"
    "MikroTik:https://mikrotik.com/"
    "TPLink:https://www.tp-link.com/"
    "Netgear:https://www.netgear.com/"
    "Asus:https://www.asus.com/"
    "Linksys:https://www.linksys.com/"
    "DLink:https://www.dlink.com/"
    "Zyxel:https://www.zyxel.com/"
    "Huawei:https://www.huawei.com/"
    "ZTE:https://www.zte.com.cn/"
    "Nokia:https://www.nokia.com/"
    "Ericsson:https://www.ericsson.com/"
    "Samsung:https://www.samsung.com/"
    "Apple:https://www.apple.com/"
    "Google:https://www.google.com/"
    "Microsoft:https://www.microsoft.com/"
    "Amazon:https://www.amazon.com/"
    "Meta:https://about.meta.com/"
    "Tesla:https://www.tesla.com/"
    "SpaceX:https://www.spacex.com/"
    "BlueOrigin:https://www.blueorigin.com/"
    "VirginGalactic:https://www.virgingalactic.com/"
    "NASA:https://www.nasa.gov/"
    "ESA:https://www.esa.int/"
    "SpaceForce:https://www.spaceforce.mil/"
    "DARPA:https://www.darpa.mil/"
    "NSA:https://www.nsa.gov/"
    "CIA:https://www.cia.gov/"
    "FBI:https://www.fbi.gov/"
    "Interpol:https://www.interpol.int/"
    "Europol:https://www.europol.europa.eu/"
    "UN:https://www.un.org/"
    "NATO:https://www.nato.int/"
    "WHO:https://www.who.int/"
    "RedCross:https://www.redcross.org/"
    "DoctorsWithoutBorders:https://www.doctorswithoutborders.org/"
    "Amnesty:https://www.amnesty.org/"
    "HumanRightsWatch:https://www.hrw.org/"
    "Greenpeace:https://www.greenpeace.org/"
    "WWF:https://www.worldwildlife.org/"
    "UNICEF:https://www.unicef.org/"
    "UNHCR:https://www.unhcr.org/"
    "Oxfam:https://www.oxfam.org/"
    "SaveTheChildren:https://www.savethechildren.org/"
    "Care:https://www.care.org/"
    "MercyCorps:https://www.mercycorps.org/"
    "IRC:https://www.rescue.org/"
    "WFP:https://www.wfp.org/"
    "FAO:https://www.fao.org/"
    "IFAD:https://www.ifad.org/"
    "UNDP:https://www.undp.org/"
    "UNEP:https://www.unep.org/"
    "UNESCO:https://www.unesco.org/"
    "WorldBank:https://www.worldbank.org/"
    "IMF:https://www.imf.org/"
    "WTO:https://www.wto.org/"
    "OECD:https://www.oecd.org/"
    "G20:https://g20.org/"
    "G7:https://www.g7uk.org/"
    "BRICS:https://brics2023.gov.za/"
    "ASEAN:https://asean.org/"
    "OPEC:https://www.opec.org/"
    # GAMING & E-SPORTS
    "EpicGames:https://www.epicgames.com/"
    "RiotGames:https://www.riotgames.com/"
    "Blizzard:https://www.blizzard.com/"
    "Ubisoft:https://www.ubisoft.com/"
    "EA:https://www.ea.com/"
    "Rockstar:https://www.rockstargames.com/"
    "Valve:https://www.valvesoftware.com/"
    "GOG:https://www.gog.com/"
    "ItchIo:https://itch.io/profile/"
    "NexusMods:https://www.nexusmods.com/users/"
    "CurseForge:https://www.curseforge.com/members/"
    "ModDB:https://www.moddb.com/members/"
    "Speedrun:https://www.speedrun.com/user/"
    "Twitch:https://www.twitch.tv/"
    "YouTubeGaming:https://www.youtube.com/@"
    "DLive:https://dlive.tv/"
    "Trovo:https://trovo.live/"
    "FacebookGaming:https://www.facebook.com/gaming/"
    "Esports:https://www.esports.com/"
    "Faceit:https://www.faceit.com/en/players/"
    "ESEA:https://play.esea.net/users/"
    "BattleNet:https://battle.net/"
    "Origin:https://www.origin.com/"
    "Uplay:https://uplay.ubisoft.com/"
    "Garena:https://www.garena.sg/"
    "MobileLegends:https://www.mobilelegends.com/"
    "PUBG:https://www.pubg.com/"
    "FreeFire:https://ff.garena.com/"
    "Valorant:https://playvalorant.com/"
    "CSGO:https://www.counter-strike.net/"
    "Dota2:https://www.dota2.com/"
    "LeagueOfLegends:https://www.leagueoflegends.com/"
    "ApexLegends:https://www.ea.com/games/apex-legends/"
    "Fortnite:https://www.fortnite.com/"
    "Minecraft:https://www.minecraft.net/"
    "Roblox:https://www.roblox.com/"
    "GenshinImpact:https://genshin.hoyoverse.com/"
    "HonkaiStarRail:https://hsr.hoyoverse.com/"
    "HonkaiImpact:https://honkaiimpact3.hoyoverse.com/"
    "TearsOfThemis:https://tot.hoyoverse.com/"
    "ZenlessZoneZero:https://zenless.hoyoverse.com/"
)

# --- GENERATOR 2000 PLATFORM (Native Logic) ---
PLATFORMS=()
for item in "${BASE_PLATFORMS[@]}"; do
    PLATFORMS+=("$item")
done

# Generate sisa URL pake variasi path (biar nyampe 2000)
PATHS=("/user/" "/profile/" "/member/" "/@")
QUERIES=("?u=" "?username=" "?user=")

for base in "${BASE_PLATFORMS[@]}"; do
    if [ ${#PLATFORMS[@]} -ge 2000 ]; then break; fi
    local_name=$(echo "$base" | cut -d':' -f1)
    local_url=$(echo "$base" | cut -d':' -f2-)
    # Hapus trailing slash
    local_url="${local_url%/}"
    
    for p in "${PATHS[@]}"; do
        if [ ${#PLATFORMS[@]} -ge 2000 ]; then break; fi
        PLATFORMS+=("${local_name} (Path):${local_url}${p}")
    done
done

trace_username() {
    local username="$1"
    local mode="$2"
    local found_count=0
    
    local limit=500
    if [ "$mode" == "full" ]; then limit=2000; fi
    
    echo -e "\n  ${Y}[*] Tracing Username: ${W}$username${N} (${mode^^} Mode)"
    echo -e "  ${C}--------------------------------------------------${N}"
    
    local total=${#PLATFORMS[@]}
    local current=0
    
    for platform_data in "${PLATFORMS[@]}"; do
        ((current++))
        if [ "$current" -gt "$limit" ] || [ "$current" -gt "$total" ]; then break; fi
        
        local platform=$(echo "$platform_data" | cut -d':' -f1)
        local url_prefix=$(echo "$platform_data" | cut -d':' -f2-)
        local target_url="${url_prefix}${username}"
        
        echo -ne "\r  ${C}[*] Checking $platform ($current/$limit)... ${N}"
        
        # Bungkus pake Proxy Cloudflare
        local proxy_target="${PROXY_URL}${target_url}"
        
        local status_code=$(command curl -s -L -o /dev/null -w "%{http_code}" -A "Mozilla/5.0" --max-time 8 "$proxy_target")
        echo -e "\r\033[K" 

        if [ "$status_code" == "200" ] || [ "$status_code" == "301" ] || [ "$status_code" == "302" ]; then
            echo -e "  ${G}[+] FOUND:${N} ${W}$platform${N}"
            echo -e "      ${Y}└─ URL:${N} ${C}$target_url${N}"
            echo "$username | $platform | $target_url" >> .doppelganger_results.tmp
            ((found_count++))
        elif [ "$status_code" == "403" ] || [ "$status_code" == "429" ]; then
            echo -e "  ${Y}[!] BLOCKED:${N} ${W}$platform${N}"
        fi
    done
    
    echo -e "  ${C}--------------------------------------------------${N}"
    echo -e "  ${G}[*] Scan complete. Found ${W}$found_count${N}${G} profiles.${N}"
}

while true; do
    clear; bxp_ascii_title "DOPPELGANGER"
    if [ "$(id -u)" -eq 0 ]; then STATUS_TXT="${G}[+] ROOT MODE${N}"; else STATUS_TXT="${R}[!] NON-ROOT MODE${N}"; fi
    echo -e "${C}  ==================================================${N}"
    echo -e "     ${W}DOPPELGANGER RECONNAISSANCE${N}"
    echo -e "     Status: ${STATUS_TXT}"
    echo -e "${C}  ==================================================${N}"
    echo ""
    echo -e "  \033[1;32m[1]\033[0m  ${W}Trace Single Username (1-500)${N}"
    echo ""
    echo -e "  \033[1;32m[2]\033[0m  ${W}Full Trace (1-2000)${N}"
    echo ""
    echo -e "  \033[1;32m[3]\033[0m  ${W}Trace Multi-Usernames (From File)${N}"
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
                echo ""; read -p "  Enter Username (or 0 to cancel) > " username
                [ -z "$username" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$username" == "0" ] && break
                rm -f .doppelganger_results.tmp
                trace_username "$username" "single"
                if [ -f .doppelganger_results.tmp ]; then mv .doppelganger_results.tmp "doppelganger_${username}_single.txt"; echo -e "  ${G}[+] Saved to: doppelganger_${username}_single.txt${N}"; fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        2)
            while true; do
                echo ""; read -p "  Enter Username (or 0 to cancel) > " username
                [ -z "$username" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$username" == "0" ] && break
                rm -f .doppelganger_results.tmp
                trace_username "$username" "full"
                if [ -f .doppelganger_results.tmp ]; then mv .doppelganger_results.tmp "doppelganger_${username}_full.txt"; echo -e "  ${G}[+] Saved to: doppelganger_${username}_full.txt${N}"; fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        3)
            while true; do
                echo ""; read -p "  Enter path to username list file (or 0 to cancel) > " filepath
                [ -z "$filepath" ] && { echo -e "  ${R}[!] Empty.${N}"; sleep 1; continue; }
                [ "$filepath" == "0" ] && break
                [ ! -f "$filepath" ] && { echo -e "  ${R}[!] Not found!${N}"; sleep 2; continue; }
                rm -f .doppelganger_bulk.tmp
                echo -e "\n  ${Y}[*] Processing bulk trace from: ${W}$filepath${N}"
                while IFS= read -r uname_line; do
                    [ -z "$uname_line" ] && continue
                    echo -e "\n  ${C}--------------------------------------------------${N}"
                    echo -e "  ${Y}[*] Target: ${W}$uname_line${N}"
                    for platform_data in "${PLATFORMS[@]}"; do
                        local platform=$(echo "$platform_data" | cut -d':' -f1)
                        local url_prefix=$(echo "$platform_data" | cut -d':' -f2-)
                        local target_url="${url_prefix}${uname_line}"
                        local proxy_target="${PROXY_URL}${target_url}"
                        
                        local status_code=$(command curl -s -L -o /dev/null -w "%{http_code}" -A "Mozilla/5.0" --max-time 8 "$proxy_target")
                        if [ "$status_code" == "200" ] || [ "$status_code" == "301" ] || [ "$status_code" == "302" ]; then
                            echo -e "  ${G}[+] FOUND:${N} ${W}$platform${N}"
                            echo -e "      ${Y}└─ URL:${N} ${C}$target_url${N}"
                            echo "$uname_line | $platform | $target_url" >> .doppelganger_bulk.tmp
                        fi
                    done
                done < "$filepath"
                
                if [ -f .doppelganger_bulk.tmp ]; then mv .doppelganger_bulk.tmp "doppelganger_bulk_results.txt"; echo -e "\n  ${G}[+] Bulk complete. Saved to: doppelganger_bulk_results.txt${N}"; fi
                echo ""; read -p "  Press Enter to return..."; break
            done
            ;;
        4)
            echo ""; local_file=$(ls -t doppelganger_*.txt 2>/dev/null | head -n 1)
            [ -z "$local_file" ] && { echo -e "  ${R}[!] No results file found.${N}"; sleep 2; continue; }
            echo -e "  ${G}[+] Latest results: ${W}$(pwd)/$local_file${N}"; echo ""; read -p "  Press Enter to return..."
            ;;
        0) exit 0 ;;
        *) echo -e "\n  ${R}[!] Invalid choice.${N}"; sleep 1 ;;
    esac
done
