#!/usr/bin/env bash

set -euo pipefail

echo "Inicializando sistema opaleiros..."
# Tries to identify the ethernet interface
IFACE="${1:-$(ip -o link show | awk -F': ' '$2 ~ /^(en|eth)/ {print $2; exit}')}"

if [[ -z "$IFACE" ]]; then
  echo "Nenhuma interface ethernet encontrada papito"
  echo "Est[a em uso: $0 <interface>"
  exit 1
fi

echo "Interface detectada: $IFACE"

# If necessary installs ethtool
if ! command -v ethtool >/dev/null 2>&1; then
    echo "ethtool não encontrado. Instalando..."

    if command -v apt >/dev/null 2>&1; then
        sudo apt update
        sudo apt install -y ethtool

    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y ethtool

    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm ethtool

    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper --non-interactive install ethtool

    elif command -v apk >/dev/null 2>&1; then
        sudo apk add ethtool

    else
        echo "❌ Gerenciador de pacotes não suportado."
        exit 1
    fi
fi

if systemctl is-active --quiet NetworkManager; then
    sudo systemctl restart NetworkManager
else
    echo "⚠️ NetworkManager não está em execução. Ignorando."
fi

echo
echo "Verificando status do EEE..."
sudo ethtool --show-eee "$IFACE"

echo
echo "Configuração aplicada."
echo "Se a velocidade estabilizar, você pode tornar essa configuração permanente."