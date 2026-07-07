#!/usr/bin/env bash

set -euo pipefail
tput civis
trap 'tput cnorm' EXIT

# Some colors I think
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
MAGENTA='\033[1;35m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
BOLD='\033[1m'
NC='\033[0m'

banner() {
    clear
    echo -e "${GREEN}"
cat << "EOF"
 ░▒▓██████▓▒░░▒▓████████▓▒░▒▓████████▓▒░
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░
░▒▓█▓▒░░▒▓█▓▒░▒▓██████▓▒░ ░▒▓██████▓▒░
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░
░▒▓█▓▒░░▒▓█▓▒░▒▓█▓▒░      ░▒▓█▓▒░
 ░▒▓██████▓▒░░▒▓████████▓▒░▒▓████████▓▒░
EOF
    echo -e "${CYAN}${BOLD}Opaleiros Energy Efficient Ethernet Disabler${NC}"
    echo -e "${GRAY}Network Optimization Utility${NC}"
    echo
}

# A function to write thing with animation etc I'm really tired rn
typewriter() {
    local text="$1"
    local speed="${2:-0.015}"

    for ((i=0; i<${#text}; i++)); do
        printf "%s" "${text:$i:1}"
        sleep "$speed"
    done

    printf "\n"
}

# Scenarios
step() {
    echo -e "${CYAN}[+]${NC} ${WHITE}$1${NC}"
}

success() {
    echo -e "${GREEN}[✔]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[✘]${NC} $1"
}

# loading. Mate it was hard asf
spinner() {
    local pid=$1
    local delay=0.08
    local spin='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'

    while kill -0 "$pid" 2>/dev/null; do
        for ((i=0;i<${#spin};i++)); do
            printf "\r${MAGENTA}[%c]${NC} ${GRAY}Processing...${NC}" "${spin:$i:1}"
            sleep "$delay"
        done
    done

    printf "\r\033[K"
}
banner

# More desnecessary stuff
echo -ne "${GREEN}"
typewriter "Initializing network diagnostics..."
echo -ne "${NC}"

sleep .3

echo -ne "${GREEN}"
typewriter "Loading hardware information..."
echo -ne "${NC}"

sleep .3

echo -ne "${GREEN}"
typewriter "Checking operating system..."
echo -e "${NC}"

echo

# Auto detect interface
IFACE="${1:-$(ip -o link show | awk -F': ' '$2 ~ /^(en|eth)/ {print $2; exit}')}"

if [[ -z "$IFACE" ]]; then
    error "No Ethernet interface found."
    exit 1
fi

success "Ethernet interface detected: ${IFACE}"

# Detect the distro pkg do verify if ethtool is installed and if it's necessary to install
if ! command -v ethtool >/dev/null 2>&1; then

    step "ethtool not installed."

    if command -v apt >/dev/null 2>&1; then

        step "Detected Debian/Ubuntu"
        (
            sudo apt update &&
            sudo apt install -y ethtool
        ) >/dev/null 2>&1 &
        spinner $!
        wait

    elif command -v dnf >/dev/null 2>&1; then

        step "Detected Fedora/RHEL"
        (
            sudo dnf install -y ethtool
        ) >/dev/null 2>&1 &
        spinner $!
        wait

    elif command -v pacman >/dev/null 2>&1; then

        step "Detected Arch/Manjaro/BigLinux"
        (
            sudo pacman -Sy --noconfirm ethtool
        ) >/dev/null 2>&1 &
        spinner $!
        wait

    elif command -v zypper >/dev/null 2>&1; then

        step "Detected openSUSE"
        (
            sudo zypper --non-interactive install ethtool
        ) >/dev/null 2>&1 &
        spinner $!
        wait

    elif command -v apk >/dev/null 2>&1; then

        step "Detected Alpine"
        (
            sudo apk add ethtool
        ) >/dev/null 2>&1 &
        spinner $!
        wait

    else
        error "Unsupported package manager."
        exit 1
    fi

    success "ethtool installed."

else
    success "ethtool already installed."
fi

echo

# Finally disable this shit
step "Disabling Energy Efficient Ethernet..."

(
sudo ethtool --set-eee "$IFACE" eee off
) >/dev/null 2>&1 &
spinner $!
wait

success "EEE successfully disabled."

echo

step "Restarting NetworkManager..."

if systemctl is-active --quiet NetworkManager; then

    (
    sudo systemctl restart NetworkManager
    ) >/dev/null 2>&1 &
    spinner $!
    wait

    success "NetworkManager restarted."

else

    warning "NetworkManager service is not running."

fi

echo

step "Validating configuration..."

sleep .4

sudo ethtool --show-eee "$IFACE"

echo

echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}${BOLD}        NETWORK OPTIMIZATION COMPLETED${NC}"
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"

echo
echo -e "${WHITE}Interface : ${CYAN}${IFACE}${NC}"
echo -e "${WHITE}EEE       : ${GREEN}Disabled${NC}"
echo

echo -e "${CYAN}Your Ethernet adapter is now running with${NC}"
echo -e "${CYAN}Energy Efficient Ethernet disabled.${NC}"

echo
echo -e "${GRAY}If this solved your instability or 10 Mbps issue,"
echo -e "consider making the configuration permanent.${NC}"
echo