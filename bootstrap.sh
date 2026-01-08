#!/bin/bash
# ============================================================
# BOOTSTRAP - ZABBIX + GRAFANA (LAB)
# ------------------------------------------------------------
# Instala y configura automáticamente:
# - MySQL
# - Zabbix Server + Frontend
# - Grafana
#
# ⚠️ CREDENCIALES SIMPLES (SOLO LAB)
# ============================================================

set -e

echo "=== Iniciando bootstrap Zabbix + Grafana ==="

# ============================================================
# 1️⃣ SISTEMA BASE
# ============================================================

apt update -y
apt install -y \
  net-tools \
  wget \
  curl \
  apt-transport-https \
  software-properties-common \
  python3-pip

# ============================================================
# 2️⃣ MYSQL
# ============================================================

apt install -y mysql-server
systemctl enable --now mysql

MYSQL_DB="zabbix"
MYSQL_USER="zabbix"
MYSQL_PASS="zabbix123"

mysql -e "CREATE DATABASE IF NOT EXISTS ${MYSQL_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;"
mysql -e "CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'localhost' IDENTIFIED BY '${MYSQL_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${MYSQL_DB}.* TO '${MYSQL_USER}'@'localhost';"
mysql -e "SET GLOBAL log_bin_trust_function_creators = 1;"

# ============================================================
# 3️⃣ ZABBIX
# ============================================================

wget -q https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu22.04_all.deb
dpkg -i zabbix-release_latest_7.0+ubuntu22.04_all.deb
apt update -y

apt install -y \
  zabbix-server-mysql \
  zabbix-frontend-php \
  zabbix-apache-conf \
  zabbix-sql-scripts \
  zabbix-agent

# Configuración mínima del server
sed -i "s/^# DBPassword=.*/DBPassword=${MYSQL_PASS}/" /etc/zabbix/zabbix_server.conf

# ============================================================
# 4️⃣ ESQUEMA ZABBIX
# ============================================================

zcat /usr/share/zabbix-sql-scripts/mysql/server.sql.gz \
  | mysql -u${MYSQL_USER} -p${MYSQL_PASS} ${MYSQL_DB}

# ============================================================
# 5️⃣ GRAFANA
# ============================================================

wget -q -O - https://packages.grafana.com/gpg.key | apt-key add -
echo "deb https://packages.grafana.com/oss/deb stable main" \
  > /etc/apt/sources.list.d/grafana.list

apt update -y
apt install -y grafana
systemctl enable --now grafana-server

# ============================================================
# 6️⃣ SERVICIOS
# ============================================================

systemctl restart \
  zabbix-server \
  zabbix-agent \
  apache2 \
  grafana-server

systemctl enable \
  zabbix-server \
  zabbix-agent \
  apache2 \
  grafana-server

# ============================================================
# 7️⃣ INFO FINAL
# ============================================================

echo "======================================="
echo " Bootstrap finalizado correctamente"
echo "---------------------------------------"
echo " Zabbix Web : http://localhost:8080"
echo " Grafana    : http://localhost:3000"
echo " Usuario Zabbix por defecto: Admin / zabbix"
echo " Usuario Grafana por defecto: admin / admin"
echo "======================================="

ip addr show
