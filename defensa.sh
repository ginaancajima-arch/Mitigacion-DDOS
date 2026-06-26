#!/bin/bash
# Nivel Arquitecto: Modo estricto para control de fallos en ejecución
set -euo pipefail

echo "[*] Iniciando ingeniería de mitigación de vectores concurrentes..."

# ==============================================================================
# REGLA DE ORO HP: Idempotencia (Limpieza Quirúrgica)
# ==============================================================================
# Borrado previo dirigido para evitar la acumulación de reglas duplicadas
sudo iptables -D INPUT -p tcp --syn --dport 80 -m limit --limit 10/s -j ACCEPT 2>/dev/null || true
sudo iptables -D INPUT -p tcp --syn --dport 80 -j DROP 2>/dev/null || true
sudo iptables -D INPUT -p tcp --dport 80 -m string --string "db.sql" --algo bm -j DROP 2>/dev/null || true

# ==============================================================================
# VECTOR 1: Mitigación de Red (Capa 4 - SYN Flood)
# ==============================================================================
echo "[*] Configurando Rate Limiting en Capa 4 y mecanismos de Kernel..."
# Forzar al Kernel a validar conexiones usando Cookies criptográficas temporales
sudo sysctl -w net.ipv4.tcp_syncookies=1

# Regla de tasa: Acepta un máximo de 10 conexiones nuevas/segundo con burst de 15
sudo iptables -A INPUT -p tcp --syn --dport 80 -m limit --limit 10/s --limit-burst 15 -j ACCEPT

# Regla de cierre: Descarta de forma global el exceso de solicitudes de inundación
sudo iptables -A INPUT -p tcp --syn --dport 80 -j DROP

# ==============================================================================
# VECTOR 2: Mitigación de Carga de Servidor (Capa 7 - Descarga de db.sql)
# ==============================================================================
echo "[*] Implementando Deep Packet Inspection (Filtro String) en Capa 7..."
# Intercepción en Netfilter para bloquear solicitudes directas al recurso pesado
sudo iptables -A INPUT -p tcp --dport 80 -m string --string "db.sql" --algo bm -j DROP

echo "[+] ¡Plan de acción desplegado de manera exitosa!"
