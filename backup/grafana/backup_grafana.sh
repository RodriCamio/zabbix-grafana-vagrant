#!/bin/bash
# ==============================================================================
# SCRIPT: backup_grafana.sh
#
# DESCRIPCIÓN:
# Realiza un backup consistente de la base de datos SQLite de Grafana.
# Para garantizar integridad:
#   - Detiene el servicio de Grafana
#   - Copia la base de datos
#   - Ajusta permisos
#   - Reinicia el servicio
#
# COMPATIBLE CON:
# - Entornos de laboratorio
# - Entornos productivos
# - Ejecución manual o por CRON
#
# NOTA:
# Este script asume ejecución como root (o con sudo).
# ==============================================================================

set -e

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ CONFIGURACIÓN                                                              │
# ╰────────────────────────────────────────────────────────────────────────────╯

# Servicio de Grafana
GRAFANA_SERVICE="grafana-server"

# Ruta de la base de datos SQLite de Grafana
GRAFANA_DB="/var/lib/grafana/grafana.db"

# Usuario y grupo de Grafana
GRAFANA_USER="grafana"
GRAFANA_GROUP="grafana"

# Directorio base de backups
BACKUP_BASE="/opt/backups/grafana"

# Fecha actual
DATE=$(date +"%Y-%m-%d")

# Directorio del backup
BACKUP_DIR="${BACKUP_BASE}/${DATE}"

# Archivo de backup
BACKUP_FILE="grafana_${DATE}.db"

# Archivo de log
LOG_FILE="/var/log/backup_grafana.log"


# ╭────────────────────────────────────────────────────────────────────────────╮
# │ INICIO                                                                     │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] ▶ Iniciando backup de Grafana" >> "$LOG_FILE"

mkdir -p "$BACKUP_DIR" || {
  echo "[$(date '+%F %T')] ❌ ERROR: No se pudo crear $BACKUP_DIR" >> "$LOG_FILE"
  exit 1
}

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ DETENER SERVICIO                                                           │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] ⏸ Deteniendo servicio $GRAFANA_SERVICE" >> "$LOG_FILE"
systemctl stop "$GRAFANA_SERVICE"

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ BACKUP                                                                     │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] 📦 Copiando base de datos" >> "$LOG_FILE"

cp "$GRAFANA_DB" "$BACKUP_DIR/$BACKUP_FILE" || {
  echo "[$(date '+%F %T')] ❌ ERROR: Falló la copia de la base" >> "$LOG_FILE"
  systemctl start "$GRAFANA_SERVICE"
  exit 2
}

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ PERMISOS                                                                   │
# ╰────────────────────────────────────────────────────────────────────────────╯

chown "$GRAFANA_USER:$GRAFANA_GROUP" "$BACKUP_DIR/$BACKUP_FILE"

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ INICIAR SERVICIO                                                           │
# ╰────────────────────────────────────────────────────────────────────────────╯

systemctl start "$GRAFANA_SERVICE"
echo "[$(date '+%F %T')] ▶ Servicio $GRAFANA_SERVICE iniciado" >> "$LOG_FILE"

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ FINAL                                                                      │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] ✅ Backup OK: $BACKUP_DIR/$BACKUP_FILE" >> "$LOG_FILE"
echo "[OK] Backup de Grafana creado: $BACKUP_DIR/$BACKUP_FILE"
