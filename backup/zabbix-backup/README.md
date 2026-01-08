### 📦 Backup de Zabbix (Base de datos + Configuración)

Este repositorio incluye un **script Bash genérico** para realizar backups **seguros, ordenados y eficientes** de **Zabbix**.

Zabbix utiliza **MySQL / MariaDB**, y algunas tablas históricas crecen rápidamente.
Por ese motivo, este script **respalda únicamente los últimos N días** de las tablas más grandes, evitando backups enormes e inmanejables.

---

### 🎯 ¿Qué hace este script?

✔ Backup de tablas históricas grandes (últimos N días)
✔ Backup de archivos de configuración de Zabbix
✔ Backups organizados por fecha y hora
✔ Compresión automática (`gzip`)
✔ Rotación automática de backups antiguos
✔ No interrumpe el servicio de Zabbix
✔ Apto para entornos productivos

---

### 📁 Estructura de backups

Por defecto, los backups se almacenan en:

```text
/opt/backups/zabbix/
```

Ejemplo:

```text
zabbix_backup_2025-02-14_03-00/
├── zabbix_history_30dias.sql.gz
├── zabbix_history_uint_30dias.sql.gz
├── zabbix_events_30dias.sql.gz
└── zabbix_config.tar.gz
```

---

### 🔧 Requisitos

* Zabbix Server instalado
* MySQL o MariaDB
* `mysqldump` disponible
* Acceso al usuario de base de datos de Zabbix

---

### 1️⃣ Instalación

```bash
sudo cp backup_zabbix.sh /usr/local/bin/backup_zabbix.sh
sudo chmod +x /usr/local/bin/backup_zabbix.sh
```

---

### 2️⃣ Configuración básica

Editar el script:

```bash
sudo nano /usr/local/bin/backup_zabbix.sh
```

Variables principales:

```bash
BACKUP_BASE="/opt/backups/zabbix"
HISTORY_DAYS=30
RETENTION_DAYS=15
ZABBIX_DB_NAME="zabbix"
```

#### 🔐 Recomendación (Producción)

Usar credenciales en `~/.my.cnf`:

```ini
[client]
user=zabbix
password=********
```

Y dejar en el script:

```bash
ZABBIX_DB_PASS=""
```

---

### 3️⃣ Ejecución manual

```bash
sudo /usr/local/bin/backup_zabbix.sh
```

Salida esperada:

```text
[OK] Backup de Zabbix creado en: /opt/backups/zabbix/zabbix_backup_2025-02-14_03-00
```

---

### 4️⃣ Automatizar con CRON

Editar crontab:

```bash
sudo crontab -e
```

Ejemplo: backup diario a las 03:00 AM

```cron
0 3 * * * /usr/local/bin/backup_zabbix.sh
```

✔ Backup diario
✔ Rotación automática
✔ Sin impacto en el servicio

---

### 🔄 Restaurar backups

#### Restaurar configuración

```bash
sudo tar -xzf zabbix_config.tar.gz -C /
sudo systemctl restart zabbix-server apache2
```

#### Restaurar tablas

```bash
gunzip zabbix_history_30dias.sql.gz
mysql zabbix < zabbix_history_30dias.sql
```

Repetir por cada tabla necesaria.

---

### ⚠️ Consideraciones importantes

* Este script **NO realiza un backup completo histórico**
* Está pensado para:

  * Recuperación ante fallos recientes
  * Migraciones
  * Auditoría
* Para históricos completos, usar dumps completos separados

---

### 📌 Buenas prácticas

✔ Probar restauraciones periódicamente
✔ Copiar backups fuera del servidor
✔ No versionar credenciales
✔ Mantener retención acorde al espacio disponible