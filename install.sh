#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║          PHANTOM SHELL — INSTALLER v2.0                                      ║
# ║          HackTheBox / Pentesting ZSH Environment Setup                       ║
# ║          Supports: Kali Linux, Parrot OS, Ubuntu, Debian                     ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

set -euo pipefail

# ─── Colors ──────────────────────────────────────────────────────────────────
R='\033[0m'
B='\033[1m'
D='\033[2m'
NEON='\033[38;2;0;255;180m'
PLASMA='\033[38;2;180;0;255m'
PULSE='\033[38;2;0;200;255m'
FLAME='\033[38;2;255;80;30m'
ACID='\033[38;2;200;255;0m'
GHOST='\033[38;2;100;100;160m'
BLOOD='\033[38;2;220;30;60m'
WHITE='\033[38;2;230;230;250m'
DIM='\033[38;2;60;60;90m'

# ─── Helpers ─────────────────────────────────────────────────────────────────
log()  { echo -e "${NEON}${B}[+]${R} ${WHITE}$*${R}"; }
info() { echo -e "${PULSE}[*]${R} ${GHOST}$*${R}"; }
warn() { echo -e "${FLAME}[!]${R} ${WHITE}$*${R}"; }
fail() { echo -e "${BLOOD}${B}[✗]${R} ${WHITE}$*${R}"; }
head_section() {
    echo ""
    echo -e "${DIM}  ─────────────────────────────────────────────────────────────────${R}"
    echo -e "${PLASMA}${B}  ◈  $*${R}"
    echo -e "${DIM}  ─────────────────────────────────────────────────────────────────${R}"
    echo ""
}

# ─── Root check ──────────────────────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
    fail "Run as root: sudo bash install.sh"
    exit 1
fi

REAL_USER="${SUDO_USER:-$(logname 2>/dev/null || echo $USER)}"
REAL_HOME=$(eval echo "~$REAL_USER")

# ─── Banner ──────────────────────────────────────────────────────────────────
clear
echo ""
echo -e "${DIM}╔══════════════════════════════════════════════════════════════════════╗${R}"
echo -e "${DIM}║${R}  ${PLASMA}${B}██████╗ ██╗  ██╗ █████╗ ███╗  ██╗████████╗ ██████╗ ███╗  ███╗${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${PLASMA}${B}██╔══██╗██║  ██║██╔══██╗████╗ ██║╚══██╔══╝██╔═══██╗████╗████║${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${NEON}${B}██████╔╝███████║███████║██╔██╗██║   ██║   ██║   ██║██╔████╔██║${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${NEON}${B}██╔═══╝ ██╔══██║██╔══██║██║╚████║   ██║   ██║   ██║██║╚██╔╝██║${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${PULSE}${B}██║     ██║  ██║██║  ██║██║ ╚███║   ██║   ╚██████╔╝██║ ╚═╝ ██║${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${PULSE}${B}╚═╝     ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}                                                                    ${DIM}║${R}"
echo -e "${DIM}║${R}  ${D}${WHITE}               PHANTOM SHELL INSTALLER v2.0                       ${R}${DIM}║${R}"
echo -e "${DIM}║${R}  ${D}${WHITE}          For: HackTheBox / CTF / Penetration Testing              ${R}${DIM}║${R}"
echo -e "${DIM}╠══════════════════════════════════════════════════════════════════════╣${R}"
echo -e "${DIM}║${R}  ${GHOST}Installing for user: ${ACID}${B}${REAL_USER}${R}$(printf '%*s' $((42 - ${#REAL_USER})) '')${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}Home directory:      ${WHITE}${REAL_HOME}${R}$(printf '%*s' $((42 - ${#REAL_HOME})) '')${DIM}║${R}"
echo -e "${DIM}╚══════════════════════════════════════════════════════════════════════╝${R}"
echo ""

# Confirm
echo -e "${FLAME}${B}This will:${R}"
echo -e "  ${GHOST}• Install zsh, oh-my-zsh, plugins, fzf, tmux, rlwrap"
echo -e "  • Install pentest tools (nmap, gobuster, feroxbuster, ...)"
echo -e "  • Deploy .zshrc to ${REAL_HOME} AND /root"
echo -e "  • Set zsh as default shell for both users"
echo -e "  • Create ~/HTB workspace structure${R}"
echo ""
read -rp "$(echo -e "${ACID}${B}  Proceed? [y/N]:${R} ")" CONFIRM
[[ "$CONFIRM" =~ ^[Yy]$ ]] || { echo -e "${GHOST}Aborted.${R}"; exit 0; }

# Detect OS
OS_ID=$(grep -oP '(?<=^ID=).+' /etc/os-release | tr -d '"' | tr '[:upper:]' '[:lower:]')
PKG_MGR=""
if command -v apt-get &>/dev/null; then PKG_MGR="apt-get";
elif command -v apt &>/dev/null; then PKG_MGR="apt";
elif command -v pacman &>/dev/null; then PKG_MGR="pacman";
elif command -v dnf &>/dev/null; then PKG_MGR="dnf";
fi

pkg_install() {
    case "$PKG_MGR" in
        apt|apt-get) DEBIAN_FRONTEND=noninteractive $PKG_MGR install -y "$@" -q ;;
        pacman)      pacman -S --noconfirm "$@" ;;
        dnf)         dnf install -y "$@" ;;
        *)           warn "Unknown pkg manager — skipping: $*" ;;
    esac
}

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 1 — System Update"
# ─────────────────────────────────────────────────────────────────────────────

info "Updating package lists..."
case "$PKG_MGR" in
    apt|apt-get) DEBIAN_FRONTEND=noninteractive $PKG_MGR update -q ;;
    pacman)      pacman -Sy ;;
    dnf)         dnf check-update || true ;;
esac
log "Package lists updated."

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 2 — Core Shell Tools"
# ─────────────────────────────────────────────────────────────────────────────

CORE_PKGS=(
    zsh git curl wget tmux rlwrap
    fzf bat exa fd-find ripgrep
    python3 python3-pip
    jq tree htop nano
    unzip tar gzip p7zip-full
    netcat-openbsd socat
    whois dnsutils
)

info "Installing core packages..."
pkg_install "${CORE_PKGS[@]}" 2>/dev/null || {
    warn "Some packages failed — trying individually..."
    for pkg in "${CORE_PKGS[@]}"; do
        pkg_install "$pkg" 2>/dev/null || warn "Skipped: $pkg"
    done
}
log "Core packages installed."

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 3 — Pentest Tools"
# ─────────────────────────────────────────────────────────────────────────────

PENTEST_PKGS=(
    nmap masscan
    gobuster dirb nikto
    hydra medusa
    john hashcat
    sqlmap
    smbclient enum4linux
    netcat-traditional
    tcpdump wireshark-cli
    hashid
    steghide exiftool binwalk
    gdb ltrace strace
    checksec
    wordlists
)

info "Installing pentesting packages..."
for pkg in "${PENTEST_PKGS[@]}"; do
    if pkg_install "$pkg" 2>/dev/null; then
        log "Installed: $pkg"
    else
        warn "Not available: $pkg (skipped)"
    fi
done

# SecLists
if [[ ! -d /usr/share/seclists ]]; then
    info "Installing SecLists..."
    if command -v apt-get &>/dev/null; then
        pkg_install seclists 2>/dev/null || {
            info "Cloning SecLists from GitHub..."
            git clone --depth=1 https://github.com/danielmiessler/SecLists.git \
                /usr/share/seclists 2>/dev/null || warn "SecLists clone failed"
        }
    else
        git clone --depth=1 https://github.com/danielmiessler/SecLists.git \
            /usr/share/seclists 2>/dev/null || warn "SecLists clone failed"
    fi
    log "SecLists ready."
else
    info "SecLists already present."
fi

# rockyou.txt
if [[ ! -f /usr/share/wordlists/rockyou.txt ]]; then
    info "Extracting rockyou.txt..."
    if [[ -f /usr/share/wordlists/rockyou.txt.gz ]]; then
        gunzip -k /usr/share/wordlists/rockyou.txt.gz
        log "rockyou.txt extracted."
    else
        mkdir -p /usr/share/wordlists
        warn "rockyou.txt not found — install with: apt install wordlists"
    fi
fi

# Feroxbuster
if ! command -v feroxbuster &>/dev/null; then
    info "Installing feroxbuster..."
    pkg_install feroxbuster 2>/dev/null || {
        FBUST_URL=$(curl -sL https://api.github.com/repos/epi052/feroxbuster/releases/latest \
            | grep browser_download_url | grep linux-x86_64.zip | cut -d'"' -f4 | head -1)
        if [[ -n "$FBUST_URL" ]]; then
            curl -sL "$FBUST_URL" -o /tmp/feroxbuster.zip
            unzip -q /tmp/feroxbuster.zip -d /tmp/fb/
            mv /tmp/fb/feroxbuster /usr/local/bin/
            chmod +x /usr/local/bin/feroxbuster
            log "feroxbuster installed from GitHub."
        else
            warn "feroxbuster: could not fetch release URL"
        fi
    }
fi

# Impacket
if ! command -v impacket-smbserver &>/dev/null; then
    info "Installing Impacket..."
    pkg_install python3-impacket impacket-scripts 2>/dev/null || \
    pip3 install impacket 2>/dev/null || \
    warn "Impacket install failed — try: pip3 install impacket"
fi

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 4 — Oh-My-Zsh (User: ${REAL_USER})"
# ─────────────────────────────────────────────────────────────────────────────

install_omz() {
    local target_user="$1"
    local target_home="$2"
    local target_omz="${target_home}/.oh-my-zsh"

    if [[ -d "$target_omz" ]]; then
        info "oh-my-zsh already installed for ${target_user}"
    else
        info "Installing oh-my-zsh for ${target_user}..."
        su - "$target_user" -c "
            RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
            sh -c \"\$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)\"
        " || {
            # Fallback: git clone
            git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$target_omz" 2>/dev/null
            chown -R "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "$target_omz"
        }
        log "oh-my-zsh installed for ${target_user}."
    fi

    local custom="${target_omz}/custom/plugins"
    mkdir -p "$custom"

    # zsh-autosuggestions
    if [[ ! -d "${custom}/zsh-autosuggestions" ]]; then
        info "Installing zsh-autosuggestions..."
        git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
            "${custom}/zsh-autosuggestions" 2>/dev/null && log "zsh-autosuggestions installed."
    fi

    # zsh-syntax-highlighting
    if [[ ! -d "${custom}/zsh-syntax-highlighting" ]]; then
        info "Installing zsh-syntax-highlighting..."
        git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
            "${custom}/zsh-syntax-highlighting" 2>/dev/null && log "zsh-syntax-highlighting installed."
    fi

    # history-substring-search
    if [[ ! -d "${custom}/zsh-history-substring-search" ]]; then
        info "Installing history-substring-search..."
        git clone --depth=1 https://github.com/zsh-users/zsh-history-substring-search \
            "${custom}/zsh-history-substring-search" 2>/dev/null
        # Enable in plugins list
        log "history-substring-search installed."
    fi

    # Fix ownership
    chown -R "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "$target_omz" 2>/dev/null || true
}

install_omz "$REAL_USER" "$REAL_HOME"

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 5 — Oh-My-Zsh (root)"
# ─────────────────────────────────────────────────────────────────────────────

if [[ "$REAL_USER" != "root" ]]; then
    install_omz "root" "/root"
else
    info "Already running as root — OMZ setup already done above."
fi

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 6 — Deploy .zshrc"
# ─────────────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZSHRC_SRC="${SCRIPT_DIR}/.zshrc"

if [[ ! -f "$ZSHRC_SRC" ]]; then
    fail ".zshrc not found at ${ZSHRC_SRC}"
    fail "Place .zshrc in the same directory as install.sh"
    exit 1
fi

deploy_zshrc() {
    local target_user="$1"
    local target_home="$2"

    # Backup existing
    if [[ -f "${target_home}/.zshrc" ]]; then
        local bak="${target_home}/.zshrc.bak.$(date +%s)"
        cp "${target_home}/.zshrc" "$bak"
        info "Backed up existing .zshrc → ${bak}"
    fi

    cp "$ZSHRC_SRC" "${target_home}/.zshrc"
    chown "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "${target_home}/.zshrc" 2>/dev/null || true
    log ".zshrc deployed to ${target_home}/"

    # Create config dirs
    local cfg="${target_home}/.config/phantom"
    mkdir -p "${cfg}/notes" "${cfg}/loot"
    chown -R "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "${target_home}/.config/phantom" 2>/dev/null || true
    log "Phantom config dir created: ${cfg}"

    # VPN directory
    mkdir -p "${target_home}/.vpn"
    chown "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "${target_home}/.vpn" 2>/dev/null || true
}

deploy_zshrc "$REAL_USER" "$REAL_HOME"

if [[ "$REAL_USER" != "root" ]]; then
    deploy_zshrc "root" "/root"
fi

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 7 — Default Shell → zsh"
# ─────────────────────────────────────────────────────────────────────────────

ZSH_BIN=$(which zsh)

set_shell() {
    local target_user="$1"
    local current_shell
    current_shell=$(getent passwd "$target_user" | cut -d: -f7)
    if [[ "$current_shell" != "$ZSH_BIN" ]]; then
        chsh -s "$ZSH_BIN" "$target_user" && log "Default shell → zsh for ${target_user}"
    else
        info "Already using zsh: ${target_user}"
    fi
}

set_shell "$REAL_USER"
[[ "$REAL_USER" != "root" ]] && set_shell "root"

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 8 — HTB Workspace Structure"
# ─────────────────────────────────────────────────────────────────────────────

create_workspace() {
    local target_user="$1"
    local target_home="$2"

    local htb="${target_home}/HTB"
    local tools="${target_home}/tools"

    mkdir -p \
        "${htb}/Machines" \
        "${htb}/Challenges/crypto" \
        "${htb}/Challenges/forensics" \
        "${htb}/Challenges/pwn" \
        "${htb}/Challenges/rev" \
        "${htb}/Challenges/web" \
        "${htb}/Challenges/misc" \
        "${htb}/Prolabs" \
        "${tools}/privesc" \
        "${tools}/web" \
        "${tools}/exploits" \
        "${tools}/custom"

    # Create workspace README
    cat > "${htb}/README.md" <<'EOF'
# HTB Workspace

## Structure
```
HTB/
├── Machines/         # One dir per box (use `box <name>`)
│   └── <BoxName>/
│       ├── nmap/     # Scan outputs
│       ├── loot/     # Flags, credentials, files
│       ├── exploit/  # Exploit scripts
│       ├── privesc/  # PrivEsc notes & scripts
│       ├── web/      # Web enum results
│       └── notes/    # README.md per box
├── Challenges/       # CTF challenges by category
└── Prolabs/          # Pro labs
```

## Quick Commands
| Command          | Description                     |
|------------------|---------------------------------|
| `t <ip>`         | Set target                      |
| `box <name>`     | Create box workspace            |
| `nq`             | Quick nmap scan                 |
| `nf`             | Full TCP scan                   |
| `revshell`       | Reverse shell payloads          |
| `l [port]`       | Start listener                  |
| `phantom`        | Full command reference          |
EOF

    chown -R "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "$htb" "$tools" 2>/dev/null || true
    log "HTB workspace created: ${htb}"
}

create_workspace "$REAL_USER" "$REAL_HOME"
[[ "$REAL_USER" != "root" ]] && create_workspace "root" "/root"

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 9 — FZF & Optional Goodies"
# ─────────────────────────────────────────────────────────────────────────────

# fzf from git (if system version is too old)
if ! command -v fzf &>/dev/null; then
    info "Installing fzf from GitHub..."
    sudo -u "$REAL_USER" bash -c "
        git clone --depth=1 https://github.com/junegunn/fzf.git ~/.fzf 2>/dev/null
        ~/.fzf/install --all --no-bash --no-fish 2>/dev/null
    " && log "fzf installed."
fi

# zoxide (smarter cd)
if ! command -v zoxide &>/dev/null; then
    info "Installing zoxide..."
    pkg_install zoxide 2>/dev/null || {
        curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash 2>/dev/null
    }
    log "zoxide installed."
fi

# bat (better cat) - sometimes called batcat on debian
if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
    ln -sf "$(which batcat)" /usr/local/bin/bat
    log "bat linked from batcat."
fi

# exa / eza (better ls)
if ! command -v eza &>/dev/null && ! command -v exa &>/dev/null; then
    info "Installing eza..."
    pkg_install eza 2>/dev/null || warn "eza not available in repos"
fi

# tmux config
TMUX_CONF_USER="${REAL_HOME}/.tmux.conf"
TMUX_CONF_ROOT="/root/.tmux.conf"

write_tmux_conf() {
    local target_file="$1"
    local target_user="$2"
    cat > "$target_file" <<'TMUXEOF'
# ── PHANTOM TMUX CONFIG ──────────────────────────────────────────
# Prefix: Ctrl+a
unbind C-b
set-option -g prefix C-a
bind-key C-a send-prefix

# True color
set -g default-terminal "screen-256color"
set -ga terminal-overrides ",*256col*:Tc"

# Mouse
set -g mouse on

# Base index 1
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on

# Faster key delay
set -s escape-time 0
set -g repeat-time 300

# Split panes
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"
unbind '"'
unbind %

# Reload config
bind r source-file ~/.tmux.conf \; display-message "⬡ config reloaded"

# Vim-style pane navigation
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R

# Pane resize
bind -r H resize-pane -L 5
bind -r J resize-pane -D 5
bind -r K resize-pane -U 5
bind -r L resize-pane -R 5

# Synchronize panes toggle
bind S setw synchronize-panes \; display-message "#{?synchronize-panes,⚡ SYNC ON,  sync off}"

# History
set -g history-limit 50000

# ── STATUS BAR ──────────────────────────────────────────────────
set -g status on
set -g status-interval 5
set -g status-position bottom
set -g status-justify left

# Colors — cyberpunk noir
STATUS_BG="#0d0d1a"
STATUS_FG="#e6e6fa"

set -g status-style "bg=#0d0d1a,fg=#e6e6fa"

# Left: session name + box
set -g status-left-length 50
set -g status-left "#[bg=#b400ff,fg=#0d0d1a,bold] ⬡ #S #[bg=#0d0d1a,fg=#b400ff]#[bg=#0d0d1a,fg=#3c3c5a] "

# Right: IP + time
set -g status-right-length 80
set -g status-right "#[fg=#3c3c5a]#[bg=#0d0d1a,fg=#3c3c5a] #{?#{==:#{pane_tty},},, }#[fg=#00c8ff]⌖ #(cat ~/.config/phantom/target 2>/dev/null || echo '---') #[fg=#3c3c5a]│ #[fg=#b400ff]#(ip addr show tun0 2>/dev/null | grep 'inet ' | awk '{print $2}' | cut -d'/' -f1 || echo 'VPN:off') #[fg=#3c3c5a]│ #[fg=#e6e6fa]%H:%M "

# Window tabs
set -g window-status-format "#[bg=#0d0d1a,fg=#3c3c5a] #I:#W "
set -g window-status-current-format "#[bg=#1a1a2e,fg=#00ffb4,bold] #I:#W#{?window_zoomed_flag, ⚡,} "
set -g window-status-separator ""

# Pane borders
set -g pane-border-style "fg=#1a1a2e"
set -g pane-active-border-style "fg=#b400ff"

# Message style
set -g message-style "bg=#b400ff,fg=#0d0d1a,bold"

# ── COPY MODE ───────────────────────────────────────────────────
setw -g mode-keys vi
bind Enter copy-mode
bind -T copy-mode-vi v send-keys -X begin-selection
bind -T copy-mode-vi y send-keys -X copy-selection-and-cancel
bind -T copy-mode-vi r send-keys -X rectangle-toggle

# ── ZSH ─────────────────────────────────────────────────────────
set -g default-shell /bin/zsh

TMUXEOF
    chown "${target_user}:$(id -gn $target_user 2>/dev/null || echo root)" "$target_file" 2>/dev/null || true
    log "tmux config deployed: ${target_file}"
}

write_tmux_conf "$TMUX_CONF_USER" "$REAL_USER"
[[ "$REAL_USER" != "root" ]] && write_tmux_conf "$TMUX_CONF_ROOT" "root"

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 10 — Python Pentest Libraries"
# ─────────────────────────────────────────────────────────────────────────────

PY_PKGS=(
    requests
    pwntools
    pycryptodome
    pyftpdlib
    impacket
    netifaces
    colorama
    beautifulsoup4
    lxml
)

info "Installing Python packages..."
for pkg in "${PY_PKGS[@]}"; do
    pip3 install "$pkg" -q 2>/dev/null && log "pip: $pkg" || warn "pip failed: $pkg"
done

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 11 — Go Tools"
# ─────────────────────────────────────────────────────────────────────────────

if command -v go &>/dev/null; then
    info "Installing Go-based tools..."

    GO_TOOLS=(
        "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"
        "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
        "github.com/projectdiscovery/httpx/cmd/httpx@latest"
        "github.com/tomnomnom/anew@latest"
        "github.com/tomnomnom/httprobe@latest"
        "github.com/tomnomnom/waybackurls@latest"
        "github.com/ffuf/ffuf/v2@latest"
    )

    for tool in "${GO_TOOLS[@]}"; do
        name=$(basename "$tool" | sed 's/@.*//')
        if ! command -v "$name" &>/dev/null; then
            su - "$REAL_USER" -c "GOPATH=\$HOME/go go install $tool 2>/dev/null" \
                && log "go install: $name" \
                || warn "go install failed: $name"
        else
            info "Already installed: $name"
        fi
    done
else
    warn "Go not installed — skipping Go tools. Install Go from https://go.dev"
fi

# ─────────────────────────────────────────────────────────────────────────────
head_section "STEP 12 — Permissions & Final Fixes"
# ─────────────────────────────────────────────────────────────────────────────

# Ensure .zsh_history exists with correct permissions
for user_home in "$REAL_HOME" "/root"; do
    touch "${user_home}/.zsh_history" 2>/dev/null || true
    chown "$(stat -c '%U' $user_home 2>/dev/null || echo root)" "${user_home}/.zsh_history" 2>/dev/null || true
    chmod 600 "${user_home}/.zsh_history" 2>/dev/null || true
done

# Create zsh cache dir
mkdir -p "${REAL_HOME}/.zsh_cache"
chown "$REAL_USER" "${REAL_HOME}/.zsh_cache" 2>/dev/null || true

mkdir -p "/root/.zsh_cache"

# Set nmap capabilities (no sudo needed)
if command -v nmap &>/dev/null; then
    setcap cap_net_raw,cap_net_admin=eip "$(which nmap)" 2>/dev/null || true
fi

log "Permissions set."

# ─────────────────────────────────────────────────────────────────────────────
# FINAL SUMMARY
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo -e "${DIM}╔══════════════════════════════════════════════════════════════════════╗${R}"
echo -e "${DIM}║${R}  ${NEON}${B}⬡  PHANTOM SHELL INSTALLATION COMPLETE${R}                          ${DIM}║${R}"
echo -e "${DIM}╠══════════════════════════════════════════════════════════════════════╣${R}"
echo -e "${DIM}║${R}                                                                    ${DIM}║${R}"
echo -e "${DIM}║${R}  ${ACID}${B}What was installed:${R}                                               ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ Oh-My-Zsh + plugins (autosuggestions, highlighting, etc.)${R}  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ Phantom .zshrc → user + root${R}                                ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ Phantom tmux config → user + root${R}                           ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ zsh set as default shell for both${R}                           ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ HTB workspace: ~/HTB/Machines + Challenges${R}                  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ pentest tools (nmap, gobuster, hydra, john, ...)${R}            ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ Python libraries (pwntools, requests, impacket, ...)${R}        ${DIM}║${R}"
echo -e "${DIM}║${R}  ${GHOST}  ✓ fzf with cyberpunk color scheme${R}                            ${DIM}║${R}"
echo -e "${DIM}║${R}                                                                    ${DIM}║${R}"
echo -e "${DIM}╠══════════════════════════════════════════════════════════════════════╣${R}"
echo -e "${DIM}║${R}  ${FLAME}${B}Next steps:${R}                                                       ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  1. Log out & log back in  (or: exec zsh)${R}                       ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  2. Put your .ovpn files in ~/.vpn/${R}                             ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  3. Run: ${NEON}vpn <file.ovpn>${R}${WHITE} to connect HTB${R}                     ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  4. Run: ${NEON}t <ip>${R}${WHITE} to set your target${R}                          ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  5. Run: ${NEON}box <BoxName>${R}${WHITE} to create workspace${R}                  ${DIM}║${R}"
echo -e "${DIM}║${R}  ${WHITE}  6. Run: ${NEON}phantom${R}${WHITE} for full command reference${R}                 ${DIM}║${R}"
echo -e "${DIM}║${R}                                                                    ${DIM}║${R}"
echo -e "${DIM}║${R}  ${PLASMA}${B}To apply NOW without relogging:${R}                                   ${DIM}║${R}"
echo -e "${DIM}║${R}  ${NEON}  exec zsh${R}                                                        ${DIM}║${R}"
echo -e "${DIM}╚══════════════════════════════════════════════════════════════════════╝${R}"
echo ""
echo -e "  ${GHOST}${D}Stay ethical. Stay sharp. Stay phantom.${R}"
echo ""
