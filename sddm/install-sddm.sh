#!/bin/bash
set -e

DOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

echo "▶ Instalando tema SDDM..."
sudo cp -r $DOT/themes/* /usr/share/sddm/themes/

echo "▶ Instalando sddm.conf..."
sudo cp $DOT/config/sddm.conf /etc/sddm.conf

echo "✔ SDDM restaurado"
