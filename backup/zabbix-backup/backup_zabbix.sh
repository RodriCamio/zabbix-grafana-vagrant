#!/bin/bash
# ==============================================================================
# SCRIPT: backup_zabbix.sh
#
# DESCRIPCIÓN:
# Realiza un backup optimizado de Zabbix que incluye:
#   - Dump de tablas grandes (últimos N días)
#   - Backup de archivos de configuración
#
# OBJETIVO:
# - Evitar backups gigantes
# - Facilitar restauraciones parciales
# - Ser seguro para entornos productivos
#
# NOTA:
# - No detiene Zabbix
# - Utiliza dumps consistentes (--single-transaction)
# - Ideal para ejecución automática por CRON
# ==============================================================================

set -e

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ CONFIGURACIÓN GENERAL                                                      │
# ╰────────────────────────────────────────────────────────────────────────────╯

# Directorio base de backups
BACKUP_BASE="/opt/backups/zabbix"

# Retención de backups (en días)
RETENTION_DAYS=15

# Días de historial a respaldar para tablas grandes
HISTORY_DAYS=30

# Fecha actual
DATE=$(date +"%Y-%m-%d_%H-%M")

# Directorio del backup actual
BACKUP_DIR="${BACKUP_BASE}/zabbix_backup_${DATE}"

# Archivo de log
LOG_FILE="/var/log/backup_zabbix.log"


# ╭────────────────────────────────────────────────────────────────────────────╮
# │ CONFIGURACIÓN BASE DE DATOS                                                │
# ╰────────────────────────────────────────────────────────────────────────────╯

# Nombre de la base de datos
ZABBIX_DB_NAME="zabbix"

# Usuario de MySQL (opcional si se usa ~/.my.cnf)
ZABBIX_DB_USER="zabbix"

# Contraseña (vacío si se usa ~/.my.cnf)
ZABBIX_DB_PASS=""

# Tablas grandes de Zabbix
LARGE_TABLES=(
  history
  history_uint
  history_str
  history_text
  history_log
  events
)

# Construcción dinámica del parámetro de auth
MYSQL_AUTH="-u${ZABBIX_DB_USER}"
[ -n "$ZABBIX_DB_PASS" ] && MYSQL_AUTH="${MYSQL_AUTH} -p${ZABBIX_DB_PASS}"


# ╭────────────────────────────────────────────────────────────────────────────╮
# │ INICIO                                                                     │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] ▶ Iniciando backup de Zabbix" >> "$LOG_FILE"

mkdir -p "$BACKUP_DIR" || {
  echo "[$(date '+%F %T')] ❌ ERROR: No se pudo crear $BACKUP_DIR" >> "$LOG_FILE"
  exit 1
}

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ BACKUP DE TABLAS GRANDES                                                   │
# ╰────────────────────────────────────────────────────────────────────────────╯

for TABLE in "${LARGE_TABLES[@]}"; do

  OUTPUT_SQL="${BACKUP_DIR}/zabbix_${TABLE}_${HISTORY_DAYS}dias.sql"

  echo "[$(date '+%F %T')] 📦 Respaldando tabla ${TABLE}" >> "$LOG_FILE"

  mysqldump \
    --no-tablespaces \
    --single-transaction \
    --quick \
    ${MYSQL_AUTH} \
    "${ZABBIX_DB_NAME}" "${TABLE}" \
    --where="clock >= UNIX_TIMESTAMP(DATE_SUB(NOW(), INTERVAL ${HISTORY_DAYS} DAY))" \
    > "$OUTPUT_SQL" || {
      echo "[$(date '+%F %T')] ⚠️ ERROR al respaldar ${TABLE}" >> "$LOG_FILE"
      continue
    }

  gzip "$OUTPUT_SQL"
done

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ BACKUP CONFIGURACIÓN                                                       │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] 📁 Respaldando configuración de Zabbix" >> "$LOG_FILE"

tar -czf "${BACKUP_DIR}/zabbix_config.tar.gz" \
  /etc/zabbix \
  /usr/share/zabbix \
  2>/dev/null || \
  echo "[$(date '+%F %T')] ⚠️ Error al respaldar configuración" >> "$LOG_FILE"

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ ROTACIÓN DE BACKUPS                                                        │
# ╰────────────────────────────────────────────────────────────────────────────╯

find "$BACKUP_BASE" \
  -type d \
  -name "zabbix_backup_*" \
  -mtime +"$RETENTION_DAYS" \
  -exec rm -rf {} \; >> "$LOG_FILE" 2>&1

# ╭────────────────────────────────────────────────────────────────────────────╮
# │ FINAL                                                                      │
# ╰────────────────────────────────────────────────────────────────────────────╯

echo "[$(date '+%F %T')] ✅ Backup de Zabbix finalizado correctamente" >> "$LOG_FILE"
echo "[OK] Backup de Zabbix creado en: $BACKUP_DIR"
