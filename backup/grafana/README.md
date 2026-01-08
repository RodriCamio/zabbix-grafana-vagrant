### 📦 Backup seguro de Grafana (SQLite)

Grafana utiliza por defecto una base de datos **SQLite**, almacenada en un único archivo (`grafana.db`).
Para evitar corrupción de datos, la forma más segura de realizar un backup es **detener el servicio durante la copia**.

Este repositorio incluye un script Bash genérico para realizar backups **seguros y automatizables**.

---

### 🎯 ¿Qué hace el script?

✔ Detiene Grafana de forma controlada
✔ Copia la base de datos SQLite
✔ Ajusta permisos correctamente
✔ Reinicia el servicio automáticamente
✔ Registra logs del proceso
✔ Apto para ejecución por CRON

---

### 📍 Ubicación de la base de datos

Ruta por defecto de Grafana:

```text
/var/lib/grafana/grafana.db
```

> Si tu instalación usa otra ruta, podés modificar la variable `GRAFANA_DB` dentro del script.

---

### 📁 Estructura de backups

Por defecto, los backups se almacenan en:

```text
/opt/backups/grafana/
```

Ejemplo:

```text
/opt/backups/grafana/
└── 2025-02-14/
    └── grafana_2025-02-14.db
```

---

### 1️⃣ Backup manual

```bash
sudo /usr/local/bin/backup_grafana.sh
```

Salida esperada:

```text
[OK] Backup de Grafana creado: /opt/backups/grafana/2025-02-14/grafana_2025-02-14.db
```

---

### 2️⃣ Instalación del script

```bash
sudo cp backup_grafana.sh /usr/local/bin/backup_grafana.sh
sudo chmod +x /usr/local/bin/backup_grafana.sh
```

---

### 3️⃣ Automatizar con CRON

Editar crontab del sistema:

```bash
sudo crontab -e
```

Ejemplo: backup diario a las 03:00 AM

```cron
0 3 * * * /usr/local/bin/backup_grafana.sh
```

✔ Un backup por día
✔ Historial organizado por fecha
✔ Sin intervención manual

---

### 📄 Logs

El script genera logs en:

```text
/var/log/backup_grafana.log
```

Ejemplo:

```text
[2025-02-14 03:00:01] ▶ Iniciando backup de Grafana
[2025-02-14 03:00:02] ⏸ Deteniendo servicio grafana-server
[2025-02-14 03:00:04] 📦 Copiando base de datos
[2025-02-14 03:00:06] ▶ Servicio grafana-server iniciado
[2025-02-14 03:00:06] ✅ Backup OK
```

---

### 🔄 Restaurar un backup

1. Detener Grafana:

```bash
sudo systemctl stop grafana-server
```

2. Restaurar la base:

```bash
sudo cp grafana_YYYY-MM-DD.db /var/lib/grafana/grafana.db
```

3. Ajustar permisos:

```bash
sudo chown grafana:grafana /var/lib/grafana/grafana.db
```

4. Iniciar Grafana:

```bash
sudo systemctl start grafana-server
```

---

### ⚠️ Consideraciones

* Durante el backup, Grafana se detiene unos segundos
* Impacto mínimo en operación
* Método recomendado para SQLite
* Para entornos muy grandes, evaluar migrar Grafana a MySQL/PostgreSQL