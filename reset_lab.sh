#!/bin/bash
# Nivel Arquitecto: Modo estricto para operaciones limpias en DevSecOps
set -euo pipefail

echo "[*] Deshaciendo políticas de firewall y restaurando línea base..."

# Remoción quirúrgica de las reglas del firewall inyectadas por el script de defensa
sudo iptables -D INPUT -p tcp --syn --dport 80 -m limit --limit 10/s -j ACCEPT 2>/dev/null || true
sudo iptables -D INPUT -p tcp --syn --dport 80 -j DROP 2>/dev/null || true
sudo iptables -D INPUT -p tcp --dport 80 -m string --string "db.sql" --algo bm -j DROP 2>/dev/null || true

# Reversión de los parámetros modificados en el Kernel
sudo sysctl -w net.ipv4.tcp_syncookies=0

echo "[+] ¡Entorno restaurado al estado original con éxito!"
