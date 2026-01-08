# Zabbix + Grafana – Entorno de Laboratorio con Vagrant

Este repositorio permite levantar de forma **rápida, reproducible y consistente** un entorno de laboratorio con:

- 🟦 **Zabbix Server**
- 🌐 **Zabbix Frontend (Apache + PHP)**
- 📊 **Grafana**
- 🐬 **MySQL**

Todo el stack se despliega automáticamente sobre una máquina virtual **Ubuntu 22.04 LTS** utilizando **Vagrant + VirtualBox**.

---

## 🎯 Objetivo del proyecto

El objetivo de este proyecto es brindar un **laboratorio genérico** para:

- Aprender y probar Zabbix
- Integrar Zabbix con Grafana
- Desarrollar y testear scripts de monitoreo
- Simular entornos reales de infraestructura
- Tener un entorno reproducible para pruebas o capacitación

⚠️ **No está pensado para producción**.  
Las credenciales y configuraciones son simples y están orientadas únicamente a laboratorio.

---

## 📦 Requisitos

Antes de comenzar, asegurate de tener instalado:

- [Vagrant](https://www.vagrantup.com/)
- [VirtualBox](https://www.virtualbox.org/)
- Sistema operativo host: Linux, macOS o Windows

---

## 📁 Estructura del repositorio

```text
zabbix-grafana-vagrant/
├── Vagrantfile
├── bootstrap.sh
├── README.md
├── requirements.txt        # (opcional)
├── zabbix/
│   └── zabbix_server.conf  # (opcional / ejemplo)
└── backups/
    └── README.md           # documentación de restores
```
---

## 🚀 Puesta en marcha

#### 1️⃣ Clonar el repositorio:
```
git clone https://github.com/tu-usuario/zabbix-grafana-vagrant.git
cd zabbix-grafana-vagrant
```

#### 2️⃣ Levantar la máquina virtual:
```
vagrant up
```

*⏳ El primer arranque puede demorar algunos minutos, ya que se descargan e instalan todos los paquetes.*

---

## 🌐 Accesos a los servicios

Una vez finalizado el `vagrant up`, los servicios estarán disponibles desde el host:

**Servicio	URL**

- Zabbix Web	http://localhost:8080

- Grafana	http://localhost:3000

## Credenciales por defecto

**Zabbix**
```
Usuario: Admin
Password: zabbix
```
**Grafana**
```
Usuario: admin
Password: admin
```
*⚠️ Grafana solicitará cambiar la contraseña en el primer ingreso.*

---

## 🧠 Detalles técnicos

**Sistema operativo:** Ubuntu 22.04 LTS

**Base de datos:** MySQL

**Zabbix:** versión 7.0

**Grafana:** OSS (repositorio oficial)

**Provisioning:** Shell script (bootstrap.sh)

---

## 🌍 Configuración de red

Por defecto, el entorno funciona únicamente con `port forwarding`, lo cual es suficiente para la mayoría de los casos de laboratorio.

IP fija / Red pública (opcional)

Si necesitás que la VM tenga una IP accesible desde la red local (por ejemplo, para monitorear otros equipos reales), podés editar el Vagrantfile:
```
USE_PUBLIC_NETWORK = true
PUBLIC_IP          = "192.168.56.50"
PUBLIC_NETMASK     = "255.255.255.0"
PUBLIC_BRIDGE      = "Nombre de tu interfaz"
DEFAULT_GATEWAY    = "192.168.56.1"
```

*⚠️ Esta sección está desactivada por defecto para evitar problemas en otros entornos.*

---

## 💾 Backups y restauraciones (opcional)
**Zabbix (MySQL)**

Podés restaurar una base de datos existente descomentando en bootstrap.sh:
```
# mysql zabbix < /vagrant/backups/zabbix_dump.sql
```
**Grafana**

Grafana utiliza `SQLite`. Para restaurar:
```
cp /vagrant/backups/grafana.db /var/lib/grafana/grafana.db
chown grafana:grafana /var/lib/grafana/grafana.db
```

*📁 Ver `backups/README.md` para más detalles.*

---

## 🧪 Casos de uso comunes

- Laboratorio personal de monitoreo

- Pruebas de templates Zabbix

- Integración Zabbix → Grafana

- Desarrollo de scripts (Python, SNMP, APIs)

- Capacitación o workshops

---

## 🧹 Comandos útiles

Apagar la VM:
```
vagrant halt
```

Eliminar la VM:
```
vagrant destroy
```

Volver a provisionar:
```
vagrant provision
```

Acceder por SSH:
```
vagrant ssh
```

---

## ⚠️ Advertencias

Las credenciales son inseguras y solo válidas para laboratorio

No exponer este entorno a Internet

No usar en producción sin hardening previo

---

## 📄 Licencia

Este proyecto se distribuye bajo licencia MIT.
Podés usarlo, modificarlo y adaptarlo libremente.

---

## 🙌 Aportes

Pull requests, sugerencias y mejoras son bienvenidas.
La idea es que este repo sirva como base genérica y clara para levantar **Zabbix + Grafana** en minutos.