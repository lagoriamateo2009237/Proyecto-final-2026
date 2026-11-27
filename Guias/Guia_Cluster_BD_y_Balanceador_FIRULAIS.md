# Guía — Clúster de bases de datos y balanceador de carga (punto 10)

**Fecha:** 26/11/2026 · **Base:** SRV-DB con MariaDB 11.8 en `192.168.20.17` (Ubuntu 26.04.1, SSH por clave, app del punto 17 migrada)
**Alcance:** clúster Galera de 2 nodos + árbitro garbd, HAProxy + Keepalived con VIP, sincronización web ↔ BD y manual de uso del clúster.

## 1. Diseño

| Componente | VM | IP | Rol |
|---|---|---|---|
| Nodo 1 | SRV-DB (existente) | `192.168.20.17` | MariaDB + Galera, HAProxy + Keepalived (MASTER de la VIP) |
| Nodo 2 | SRV-DB02 (clon) | `192.168.20.22` | MariaDB + Galera, HAProxy + Keepalived (BACKUP de la VIP) |
| Árbitro | garbd en SRV-WEB | `192.168.20.30` | Evita el *split-brain* (quórum con 3 votos) |
| **VIP** | Keepalived | `192.168.20.25` | Punto único de acceso para la app: `3306` (BD) y `80` (web) |

La app web deja de apuntar a `192.168.20.17` y pasa a apuntar a la **VIP `192.168.20.25`**. Si un nodo se cae, la VIP migra al otro y el servicio sigue.

> Con 2 nodos solo, la caída de la red entre ellos separa el clúster (*split-brain*). El garbd en SRV-WEB agrega un tercer voto sin casi consumir RAM.

---

## 2. Clonar SRV-DB → SRV-DB02 (desde el host)

Con la VM apagada (apagar desde PuTTY con `sudo poweroff`):

```bash
VBoxManage list vms                          # verificar el nombre real de la VM
VBoxManage snapshot "SRV-DB" take "antes-clonar"
VBoxManage clonevm "SRV-DB" --name "SRV-DB02" --register
VBoxManage startvm "SRV-DB02" --type headless
```

Primera entrada a SRV-DB02 (desde el host o consola de VirtualBox, luego ya por PuTTY a `.22`):

```bash
sudo hostnamectl set-hostname SRV-DB02
sudo rm -f /etc/machine-id && sudo systemd-machine-id-setup
sudo rm /etc/ssh/ssh_host_* && sudo dpkg-reconfigure openssh-server   # claves SSH propias
```

Cambiar la IP (el archivo puede llamarse distinto, buscar con `ls /etc/netplan/`):

```bash
sudo nano /etc/netplan/50-cloud-init.yaml    # 192.168.20.17 → 192.168.20.22
sudo netplan apply
ip a                                          # verificar .22
```

Capturar: hostname nuevo, `ip a` con .22, login por PuTTY a `192.168.20.22`.

---

## 3. Firewall (UFW) en ambos nodos

El 3306 estaba abierto solo para SRV-WEB; el clúster necesita más puertos entre los 3 componentes:

```bash
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 3306        # BD + health checks
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4444        # SST (mariabackup)
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4567:4568   # replicación Galera
sudo ufw allow proto udp from 192.168.20.0/24 to any port 4567
sudo ufw status numbered
```

---

## 4. Configurar Galera (igual en ambos nodos, cambiando el nombre/IP)

Crear `/etc/mysql/mariadb.conf.d/60-galera.cnf`:

```ini
[mariadb]
binlog_format=ROW
default-storage-engine=InnoDB
innodb_autoinc_lock_mode=2
bind-address=192.168.20.17            # en DB02: 192.168.20.22

# --- Clúster Galera ---
wsrep_on=ON
wsrep_provider=/usr/lib/galera/libgalera_smm.so
wsrep_cluster_name=FIRULAIS_DB
wsrep_cluster_address=gcomm://192.168.20.17,192.168.20.22,192.168.20.30
wsrep_node_name=SRV-DB01              # en DB02: SRV-DB02
wsrep_node_address=192.168.20.17      # en DB02: 192.168.20.22
wsrep_sst_method=mariabackup
wsrep_sst_auth=sst:FirulaisSST26
```

> `bind-address` con la IP propia (no `0.0.0.0`) es lo que permite que HAProxy use la VIP `:3306` sin conflicto de puerto. El `.30` en `wsrep_cluster_address` es el garbd.

Usuario para las copias SST (solo en DB01, se replica al unirse DB02):

```sql
CREATE USER 'sst'@'localhost' IDENTIFIED BY 'FirulaisSST26';
GRANT PROCESS, RELOAD, LOCK TABLES, REPLICATION CLIENT ON *.* TO 'sst'@'localhost';
FLUSH PRIVILEGES;
```

### Arrancar el clúster

```bash
# En DB01 (192.168.20.17) — SOLO la primera vez:
sudo systemctl stop mariadb
sudo galera_new_cluster               # inicializa el clúster

# En DB02 (192.168.20.22):
sudo systemctl restart mariadb        # pide SST (copia completa desde DB01) y se une
```

### Verificar

```sql
SHOW STATUS LIKE 'wsrep_cluster_size';   -- 3 (2 nodos + garbd)
SHOW STATUS LIKE 'wsrep_ready';          -- ON
SHOW STATUS LIKE 'wsrep_cluster_status'; -- Primary
```

Capturar: `60-galera.cnf`, `galera_new_cluster`, el estado `wsrep_*` en ambos nodos y el log de la SST en DB02 (`sudo tail -50 /var/log/mysql/error.log`).

---

## 5. Árbitro garbd en SRV-WEB

```bash
sudo apt install galera-arbitrator-3
```

En `/etc/default/garbd`:

```bash
GARBDA_OPTS="-a gcomm://192.168.20.17,192.168.20.22 -g FIRULAIS_DB -d"
```

```bash
sudo systemctl enable --now garbd
```

Verificar en cualquier nodo: `wsrep_cluster_size` pasa a **3**. Capturar el servicio activo y el estado.

---

## 6. HAProxy + Keepalived (en DB01 y DB02)

```bash
sudo apt install haproxy keepalived
```

### 6.1 Usuario de health check (en DB01, se replica)

```sql
CREATE USER 'haproxy_check'@'192.168.20.17';
CREATE USER 'haproxy_check'@'192.168.20.22';
```

### 6.2 `/etc/haproxy/haproxy.cfg` (idéntico en ambos nodos)

```ini
global
    log /dev/log local0
    maxconn 2048

defaults
    log     global
    mode    tcp
    timeout connect 5s
    timeout client  30s
    timeout server  30s

# ---- Base de datos: la app se conecta a la VIP:3306 ----
frontend mysql_vip
    bind 192.168.20.25:3306
    default_backend galera

backend galera
    balance leastconn
    option mysql-check user haproxy_check
    server db01 192.168.20.17:3306 check
    server db02 192.168.20.22:3306 check

# ---- Balanceo de la web: VIP:80 reparte entre servidores web ----
frontend web_vip
    bind *:80
    default_backend web

backend web
    balance roundrobin
    option httpchk GET /
    server web01 192.168.20.30:80 check
    # server web02 192.168.20.32:80 check   # futuro clon de SRV-WEB

listen stats
    bind *:8404
    stats enable
    stats uri /stats
```

### 6.3 `/etc/keepalived/keepalived.conf`

DB01 (MASTER, prioridad más alta):

```ini
vrrp_instance VI_DB {
    state MASTER
    interface enp0s3            # nombre real de la NIC interna (ip a)
    virtual_router_id 25
    priority 150
    virtual_ipaddress {
        192.168.20.25/24
    }
}
```

DB02 (BACKUP): igual con `state BACKUP` y `priority 100`.

```bash
sudo systemctl restart haproxy keepalived
ip a | grep 192.168.20.25        # la VIP está en DB01
```

Capturar: `haproxy.cfg`, `keepalived.conf`, `ip a` con la VIP y la página de estadísticas `http://192.168.20.25:8404/stats` (verde = backends arriba).

---

## 7. Sincronización web ↔ BD y prueba con la app

1. En SRV-WEB, cambiar la conexión de la app (`~/app-dai`) de `192.168.20.17:3306` a **`192.168.20.25:3306`**.
2. Crear una tabla de prueba desde PuTTY a DB01 y verificarla en DB02:

```sql
CREATE DATABASE IF NOT EXISTS prueba_cluster;
USE prueba_cluster;
CREATE TABLE t (id INT AUTO_INCREMENT PRIMARY KEY, nodo VARCHAR(20), fecha DATETIME DEFAULT NOW());
INSERT INTO t (nodo) VALUES ('escrito_desde_db01');
```

3. Leer desde DB02: `SELECT * FROM prueba_cluster.t;` → aparece la fila (replicación OK).
4. Escribir desde DB02 y leer desde DB01 → el clúster es multidireccional.
5. Probar la app del punto 17 funcionando contra la VIP.

**Sincronización del contenido web** (si se agrega un segundo servidor web): el código se mantiene en el repositorio (`git pull`) y los archivos subidos se sincronizan con `rsync -avz /var/www/html/ usuario@192.168.20.32:/var/www/html/`; HAProxy reparte entre ambos con `check`.

---

## 8. Prueba de tolerancia a fallos

| Prueba | Qué hacer | Resultado esperado |
|---|---|---|
| Caída de un nodo BD | `sudo systemctl stop mariadb` en DB01 | App sigue por la VIP (DB02 la atiende); HAProxy marca db01 DOWN |
| Recuperación del nodo | `sudo systemctl start mariadb` en DB01 | IST/SST automático, vuelve al clúster, estado UP |
| Caída del dueño de la VIP | `sudo poweroff` en DB01 | Keepalived pasa la VIP a DB02 en segundos |
| Caída de SRV-WEB (garbd) | apagar la VM | El clúster sigue con quórum (2 de 3 votos), tamaño 2 |

Capturar cada paso: estado de HAProxy antes/después, la app respondiendo con un nodo caído y la VIP migrada (`ip a` en DB02).

---

## 9. Manual de uso del clúster (exigido por el enunciado)

**Arranque en frío (todo apagado):** encender primero el nodo con más datos recientes (comparar `wsrep_last_committed` con el clúster caído, si se anotó; por defecto DB01) y ejecutar `sudo galera_new_cluster` en él. Después `sudo systemctl start mariadb` en el resto (y `garbd` arranca solo). Nunca ejecutar `galera_new_cluster` si el otro nodo está arriba: se crean dos clústeres separados.

**Estado del clúster:**

```sql
SHOW STATUS LIKE 'wsrep%';
-- Claves: wsrep_cluster_size, wsrep_ready (ON), wsrep_cluster_status (Primary),
-- wsrep_local_state (Synced), wsrep_last_committed (igual en todos los nodos)
```

**Recuperación de un nodo caído:** con `sudo systemctl start mariadb` vuelve solo. Si estuvo caído poco tiempo hace **IST** (reenvío incremental de transacciones, rápido); si estuvo mucho tiempo o su datos/ está corrupto hace **SST** (copia completa desde un donante con `mariabackup`). El tipo queda en el log: `sudo grep -E "IST|SST" /var/log/mysql/error.log`.

**Agregar un nodo nuevo:** instalar MariaDB + Galera, configurar `60-galera.cnf` con su nombre/IP, agregarlo a `wsrep_cluster_address` en los demás (opcional, Galera lo acepta igual) y `systemctl start mariadb`: entra por SST. Si el nodo tiene datos viejos, borrar `/var/lib/mysql/*` antes para forzar SST limpio.

**Respaldo:** desde la VIP (va a cualquier nodo sano): `mysqldump -h 192.168.20.25 -u root -p --all-databases > backup_$(date +%F).sql`. No respaldar apuntando a un nodo fijo.

**Regla de oro:** el clúster se administra desde la **VIP `192.168.20.25`**; las IP de nodos solo se usan para mantenimiento.

---

## 10. Checklist de capturas (todas desde PuTTY en Windows)

- [ ] PuTTY: sesión abierta a `192.168.20.17` y a `192.168.20.22` (falta desde fase anterior)
- [ ] Clonación: hostname SRV-DB02, `ip a` con `.22`
- [ ] UFW con los puertos 3306/4444/4567-4568
- [ ] `60-galera.cnf` en ambos nodos
- [ ] `galera_new_cluster` y join de DB02 (log de SST)
- [ ] `wsrep_cluster_size=3` y `wsrep_ready=ON` en ambos nodos
- [ ] Tabla de prueba creada en DB01 y leída en DB02 (y viceversa)
- [ ] garbd activo en SRV-WEB
- [ ] `haproxy.cfg`, `keepalived.conf` y VIP en `ip a`
- [ ] Página de stats de HAProxy con los backends verdes
- [ ] App del punto 17 funcionando contra `192.168.20.25`
- [ ] Prueba de fallo: nodo caído, app respondiendo y VIP migrada
