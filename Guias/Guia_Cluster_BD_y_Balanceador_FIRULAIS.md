# Guía — Clúster de bases de datos y balanceador de carga (punto 10)

**Fecha:** 26/11/2026 (corregida el 30/11/2026) · **Base:** SRV-DB con MariaDB 11.8 en `192.168.20.17` (VM `SRV-DATABASE`, Ubuntu 26.04.1, SSH por clave, app del punto 17 migrada)
**Alcance:** clúster Galera de 2 nodos + árbitro garbd, HAProxy + Keepalived con VIP, sincronización web ↔ BD y manual de uso del clúster.

## 1. Diseño

| Componente | VM | IP | Rol |
|---|---|---|---|
| Nodo 1 | SRV-DATABASE (existente, hostname `srv-db`) | `192.168.20.17` | MariaDB + Galera, HAProxy + Keepalived (MASTER de la VIP) |
| Nodo 2 | SRV-DB02 (clon) | `192.168.20.22` | MariaDB + Galera, HAProxy + Keepalived (BACKUP de la VIP) |
| Árbitro | garbd en SRV-WEB | `192.168.20.18` | Evita el *split-brain* (quórum con 3 votos) |
| **VIP** | Keepalived | `192.168.20.25` | Punto único de acceso para la app: `3306` (BD) y `80` (web) |

La app web deja de apuntar a `192.168.20.17` y pasa a apuntar a la **VIP `192.168.20.25`**. Si un nodo se cae, la VIP migra al otro y el servicio sigue.

> Con 2 nodos solo, la caída de la red entre ellos separa el clúster (*split-brain*). El garbd en SRV-WEB agrega un tercer voto sin casi consumir RAM.

**Antes de empezar:**

- La PC host tiene 7,5 GB de RAM: con DB01, DB02 y SRV-WEB prendidas (1 GB cada una) alcanza, pero **la clonación y la primera copia (SST) a DB02 se hacen con una sola VM trabajando**. Dos VMs escribiendo mucho a la vez en el disco del host ya dejaron una VM en modo de solo lectura.
- En la red donde se presente (192.168.20.0/24), verificar con `ping` que **`.22` y `.25` estén libres**.

---

## 2. Clonar SRV-DATABASE → SRV-DB02 (desde el host)

Con la VM apagada (apagar desde PuTTY con `sudo poweroff`):

```bash
VBoxManage list vms                                   # la VM de SRV-DB se llama SRV-DATABASE
VBoxManage snapshot "SRV-DATABASE" take "antes-cluster"   # punto de vuelta atrás para DB01
VBoxManage clonevm "SRV-DATABASE" --name "SRV-DB02" --register   # MAC nueva por defecto
```

**El clon arranca con la misma IP que DB01 (`.17`)**: la primera vez se prende **solo SRV-DB02**, con DB01 apagada, y se cambia la IP antes de prender las dos.

```bash
VBoxManage startvm "SRV-DB02" --type gui
```

En la consola de SRV-DB02 (usuario `firulais`):

```bash
sudo hostnamectl set-hostname srv-db02
sudo sed -i 's/\bsrv-db\b/srv-db02/' /etc/hosts                    # línea 127.0.1.1
sudo rm -f /etc/machine-id && sudo systemd-machine-id-setup         # identificador propio
sudo rm /etc/ssh/ssh_host_* && sudo ssh-keygen -A && sudo systemctl restart ssh   # claves SSH propias
sudo sed -i 's/192.168.20.17/192.168.20.22/' /etc/netplan/60-firulais.yaml
sudo netplan apply
ip -br a                                                            # verificar .22
```

Después se pueden prender las dos. Capturar: hostname nuevo, `ip -br a` con `.22` y login por PuTTY a `192.168.20.22` (PuTTY avisa que la huella es nueva: es lo esperado, porque se regeneraron las claves).

---

## 3. Firewall (UFW) en ambos nodos

El 3306 estaba abierto solo para SRV-WEB; el clúster necesita más puertos entre los 3 componentes:

```bash
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 3306        # BD (HAProxy y health checks)
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4444        # SST (mariabackup)
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4567:4568   # replicación Galera
sudo ufw allow proto udp from 192.168.20.0/24 to any port 4567
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 80          # balanceo web por la VIP
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 8404        # estadísticas de HAProxy
```

**Keepalived (VRRP):** los nodos se avisan quién tiene la VIP con el protocolo VRRP (n.º 112), que UFW bloquea. Sin esto, los dos nodos se quedan con la VIP a la vez. En `/etc/ufw/before.rules`, antes de la última línea `COMMIT`, agregar:

```
# Keepalived: anuncios VRRP entre los nodos del clúster
-A ufw-before-input -p vrrp -s 192.168.20.0/24 -j ACCEPT
```

```bash
sudo ufw reload
sudo ufw status numbered
```

En **SRV-WEB** (por el árbitro):

```bash
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4567
```

---

## 4. Configurar Galera (igual en ambos nodos, cambiando el nombre/IP)

Instalar el proveedor de replicación y la herramienta de copia (no vienen con `mariadb-server`):

```bash
sudo apt install galera-4 mariadb-backup
```

Usuario para las copias SST — **en DB01, con MariaDB funcionando normal, antes de arrancar el clúster** (DB02 lo recibe con la copia):

```sql
CREATE USER 'sst'@'localhost' IDENTIFIED BY 'CLAVE_SST';
GRANT RELOAD, PROCESS, LOCK TABLES, BINLOG MONITOR ON *.* TO 'sst'@'localhost';
```

> `CLAVE_SST` se reemplaza por una clave propia y se guarda en KeePassXC; no se sube al repositorio.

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
wsrep_cluster_address=gcomm://192.168.20.17,192.168.20.22,192.168.20.18
wsrep_node_name=SRV-DB01              # en DB02: SRV-DB02
wsrep_node_address=192.168.20.17      # en DB02: 192.168.20.22
wsrep_sst_method=mariabackup
wsrep_sst_auth=sst:CLAVE_SST
```

```bash
sudo chown root:mysql /etc/mysql/mariadb.conf.d/60-galera.cnf   # MariaDB corre como mysql: tiene que poder leerlo
sudo chmod 640 /etc/mysql/mariadb.conf.d/60-galera.cnf          # tiene la clave SST
```

> `bind-address` con la IP propia (no `0.0.0.0`) es lo que permite que HAProxy use la VIP `:3306` sin conflicto de puerto. El `.18` en `wsrep_cluster_address` es el garbd de SRV-WEB.

### AppArmor (en los dos nodos, antes de arrancar)

El perfil de AppArmor que trae Ubuntu para MariaDB **no deja ejecutar el script de copia** (SST). Sin esto, DB02 se
conecta al clúster y MariaDB se cae al pedir la copia, con estos mensajes:

```
[ERROR] WSREP: posix_spawnp(wsrep_sst_mariabackup --role 'joiner' ...) failed: 13
audit: apparmor="DENIED" operation="exec" profile="mariadbd" name="/usr/bin/dash"
```

Solución usada (30/11): desactivar ese perfil en DB01 y DB02 (decisión de seguridad documentada en el informe; la
base sigue limitada por UFW a la red interna):

```bash
sudo ln -s /etc/apparmor.d/mariadbd /etc/apparmor.d/disable/mariadbd   # no se carga al arrancar
sudo apparmor_parser -R /etc/apparmor.d/mariadbd                         # se descarga ahora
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
SHOW STATUS LIKE 'wsrep_cluster_size';   -- 2 (3 cuando arranque el garbd)
SHOW STATUS LIKE 'wsrep_ready';          -- ON
SHOW STATUS LIKE 'wsrep_cluster_status'; -- Primary
```

Capturar: `60-galera.cnf`, `galera_new_cluster`, el estado `wsrep_*` en ambos nodos y el log de la SST en DB02 (`sudo journalctl -u mariadb -n 50`).

---

## 5. Árbitro garbd en SRV-WEB (192.168.20.18)

MariaDB 11.8 usa Galera 4, así que el árbitro tiene que ser el de la versión 4 (`galera-arbitrator-3` no se entiende con estos nodos):

```bash
sudo apt install galera-arbitrator-4
```

En Ubuntu el servicio se llama **`garb`** (`garbd` es solo un alias) y se configura en **`/etc/default/garb`** (nodos separados por espacios, con el puerto):

```bash
GALERA_NODES="192.168.20.17:4567 192.168.20.22:4567"
GALERA_GROUP="FIRULAIS_DB"
```

```bash
sudo ufw allow proto tcp from 192.168.20.0/24 to any port 4567
sudo systemctl enable --now garb
sudo journalctl -u garb -n 20        # si no queda activo: revisar GALERA_GROUP (= wsrep_cluster_name) y las IPs
```

> En SRV-WEB ya está instalado y apagado; el comando `sudo ARBITRO=si conectar-cluster` escribe este archivo y lo prende (ver `Conectar_SRV-WEB_al_cluster_FIRULAIS.md`).

Verificar en cualquier nodo: `wsrep_cluster_size` pasa a **3**. Capturar el servicio activo y el estado.

---

## 6. HAProxy + Keepalived (en DB01 y DB02)

```bash
sudo apt install haproxy keepalived
```

HAProxy escucha en la VIP, pero en el nodo BACKUP la VIP no está asignada y HAProxy no arrancaría. Permitirle escuchar en una IP que todavía no tiene (en los dos nodos):

```bash
echo 'net.ipv4.ip_nonlocal_bind=1' | sudo tee /etc/sysctl.d/90-haproxy-vip.conf
sudo sysctl --system
```

### 6.1 Usuarios (en DB01, se replican)

Usuario de health check de HAProxy:

```sql
CREATE USER 'haproxy_check'@'192.168.20.17';
CREATE USER 'haproxy_check'@'192.168.20.22';
```

Usuario de la app: hoy existe `'firulais'@'192.168.20.18'` (SRV-WEB). Al entrar por la VIP, MariaDB ve la conexión **desde el nodo que tiene HAProxy** (`.17` o `.22`), no desde SRV-WEB, así que hay que crear el mismo usuario para esas IPs, con la misma clave y los mismos permisos:

```sql
SHOW GRANTS FOR 'firulais'@'192.168.20.18';          -- copiar estos permisos
CREATE USER 'firulais'@'192.168.20.17' IDENTIFIED BY 'LA_MISMA_CLAVE';
CREATE USER 'firulais'@'192.168.20.22' IDENTIFIED BY 'LA_MISMA_CLAVE';
GRANT ALL PRIVILEGES ON firulais.* TO 'firulais'@'192.168.20.17', 'firulais'@'192.168.20.22';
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
    bind 192.168.20.25:80
    mode http
    default_backend web

backend web
    mode http
    balance roundrobin
    option httpchk GET /
    server web01 192.168.20.18:80 check
    # server web02 192.168.20.32:80 check   # futuro clon de SRV-WEB

listen stats
    bind *:8404
    mode http
    stats enable
    stats uri /stats
```

### 6.3 `/etc/keepalived/keepalived.conf`

DB01 (MASTER, prioridad más alta):

```ini
vrrp_instance VI_DB {
    state MASTER
    interface enp0s3            # nombre real de la NIC (ip -br a)
    virtual_router_id 25
    priority 150
    advert_int 1
    unicast_src_ip 192.168.20.17   # avisos VRRP directo al otro nodo
    unicast_peer {
        192.168.20.22
    }
    virtual_ipaddress {
        192.168.20.25/24
    }
}
```

DB02 (BACKUP): igual con `state BACKUP`, `priority 100`, `unicast_src_ip 192.168.20.22` y `unicast_peer` `192.168.20.17`.
Con *unicast* los avisos no dependen de la multidifusión, que en el puente sobre Wi-Fi no es confiable.

```bash
sudo systemctl restart haproxy keepalived
ip -br a | grep 192.168.20.25    # la VIP está en DB01 (y NO en DB02)
```

Capturar: `haproxy.cfg`, `keepalived.conf`, `ip -br a` con la VIP y la página de estadísticas `http://192.168.20.25:8404/stats` (verde = backends arriba).

---

## 7. Conectar la app (SRV-WEB) y probar la sincronización

> **Atajo:** en SRV-WEB está instalado `sudo conectar-cluster` (y `sudo volver-a-srv-db` para deshacer), que hace los pasos 1 y 2 con verificaciones. Paso a paso para el día de la presentación: `Conectar_SRV-WEB_al_cluster_FIRULAIS.md`. Antes, en el clúster hay que cargar la base `firulais` y el usuario de la app (sección 6.1).

1. En **SRV-WEB**, la app recibe los datos de la base desde NGINX (`fastcgi_param`). Cambiar la IP de la base por la VIP:

```bash
sudo sed -i 's/fastcgi_param DB_HOST 192.168.20.17;/fastcgi_param DB_HOST 192.168.20.25;/' /etc/nginx/sites-available/firulais
# para que la web también responda cuando se entra por la VIP (http://192.168.20.25/):
sudo sed -i 's/server_name firulais.local 192.168.20.18;/server_name firulais.local 192.168.20.18 192.168.20.25;/' /etc/nginx/sites-available/firulais
grep -nE "DB_HOST|server_name" /etc/nginx/sites-available/firulais   # verificar los dos cambios
sudo nginx -t && sudo systemctl reload nginx
```

2. Probar desde SRV-WEB (pide la clave del usuario `firulais` de la base); `@@hostname` muestra qué nodo atendió:

```bash
mariadb -h 192.168.20.25 -u firulais -p firulais -e "SELECT @@hostname, COUNT(*) FROM equipos;"
```

3. Crear una tabla de prueba desde PuTTY a DB01 y verificarla en DB02:

```sql
CREATE DATABASE IF NOT EXISTS prueba_cluster;
USE prueba_cluster;
CREATE TABLE t (id INT AUTO_INCREMENT PRIMARY KEY, nodo VARCHAR(20), fecha DATETIME DEFAULT NOW());
INSERT INTO t (nodo) VALUES ('escrito_desde_db01');
```

4. Leer desde DB02: `SELECT * FROM prueba_cluster.t;` → aparece la fila (replicación OK).
5. Escribir desde DB02 y leer desde DB01 → el clúster es multidireccional.
6. Entrar a la app (punto 17) e iniciar sesión: funciona contra la VIP.

**Sincronización del contenido web** (si se agrega un segundo servidor web): el código se mantiene en el repositorio (`git pull`) y los archivos subidos se sincronizan con `rsync -avz /var/www/firulais/ usuario@192.168.20.32:/var/www/firulais/`; HAProxy reparte entre ambos con `check`.

---

## 8. Prueba de tolerancia a fallos

| Prueba | Qué hacer | Resultado esperado |
|---|---|---|
| Caída de un nodo BD | `sudo systemctl stop mariadb` en el nodo que muestra `@@hostname` | La app sigue por la VIP; el `SELECT @@hostname` del paso 7.2 muestra el otro nodo; HAProxy marca el caído DOWN |
| Recuperación del nodo | `sudo systemctl start mariadb` en ese nodo | IST/SST automático, vuelve al clúster, estado UP |
| Caída del dueño de la VIP | `sudo poweroff` en DB01 | Keepalived pasa la VIP a DB02 en segundos |
| Caída de SRV-WEB (garbd) | apagar la VM | El clúster sigue con quórum (2 de 3 votos), tamaño 2 |

Capturar cada paso: estado de HAProxy antes/después, la app respondiendo con un nodo caído y la VIP migrada (`ip -br a` en DB02).

---

## 9. Manual de uso del clúster (exigido por el enunciado)

**Arranque en frío (todo apagado):** encender primero el nodo con más datos recientes (en Ubuntu 26.04 los datos están en `/var/lib/mariadb/`: ver `safe_to_bootstrap: 1` en `/var/lib/mariadb/grastate.dat`; si los dos nodos se apagaron en orden, es el último que se apagó: DB01) y ejecutar `sudo galera_new_cluster` en él. Después `sudo systemctl start mariadb` en el otro nodo (y `garbd` arranca solo con SRV-WEB). Nunca ejecutar `galera_new_cluster` si el otro nodo está arriba: se crean dos clústeres separados.

**Estado del clúster:**

```sql
SHOW STATUS LIKE 'wsrep%';
-- Claves: wsrep_cluster_size, wsrep_ready (ON), wsrep_cluster_status (Primary),
-- wsrep_local_state_comment (Synced), wsrep_last_committed (igual en todos los nodos)
```

**Recuperación de un nodo caído:** con `sudo systemctl start mariadb` vuelve solo. Si estuvo caído poco tiempo hace **IST** (reenvío incremental de transacciones, rápido); si estuvo mucho tiempo o su `datadir` está dañado hace **SST** (copia completa desde un donante con `mariabackup`). El tipo queda en el log: `sudo journalctl -u mariadb | grep -E "IST|SST"`.

**Agregar un nodo nuevo:** instalar MariaDB + `galera-4` + `mariadb-backup`, configurar `60-galera.cnf` con su nombre/IP, agregarlo a `wsrep_cluster_address` en los demás (opcional, Galera lo acepta igual) y `systemctl start mariadb`: entra por SST. Si el nodo tiene datos viejos, borrar `/var/lib/mysql/*` antes para forzar SST limpio.

**Respaldo:** en cualquier nodo sincronizado (`Synced`): `sudo mariadb-dump --all-databases --single-transaction > backup_$(date +%F).sql`.

**Regla de oro:** la app usa la **VIP `192.168.20.25`**; las IP de nodos solo se usan para mantenimiento.

---

## 10. Checklist de capturas (todas desde PuTTY en Windows)

- [x] PuTTY: sesión abierta a SRV-DB (30/11, por la IP temporal 10.0.0.17 en la red de pruebas)
- [ ] PuTTY: sesión abierta a `192.168.20.22`
- [ ] Clonación: hostname srv-db02, `ip -br a` con `.22`
- [ ] UFW con los puertos 3306/4444/4567-4568 y la regla VRRP
- [ ] `60-galera.cnf` en ambos nodos
- [ ] `galera_new_cluster` y join de DB02 (log de SST)
- [ ] `wsrep_cluster_size=3` y `wsrep_ready=ON` en ambos nodos
- [ ] Tabla de prueba creada en DB01 y leída en DB02 (y viceversa)
- [ ] garbd activo en SRV-WEB
- [ ] `haproxy.cfg`, `keepalived.conf` y VIP en `ip -br a`
- [ ] Página de stats de HAProxy con los backends verdes
- [ ] App del punto 17 funcionando contra `192.168.20.25`
- [ ] Prueba de fallo: nodo caído, app respondiendo y VIP migrada

---

## Correcciones respecto de la versión del 26/11

- SRV-WEB es `192.168.20.18`, no `.30` (garbd, `wsrep_cluster_address` y backend web de HAProxy).
- La VM de SRV-DB se llama `SRV-DATABASE` y su netplan es `60-firulais.yaml`; el clon arranca con la IP `.17` y se prende solo hasta cambiarla.
- Faltaba instalar `galera-4` y `mariadb-backup` en los nodos; el árbitro es `galera-arbitrator-4`, servicio `garb` con `/etc/default/garb` (`GALERA_NODES`/`GALERA_GROUP`).
- `net.ipv4.ip_nonlocal_bind=1` para que HAProxy arranque en el nodo BACKUP, y regla VRRP en UFW para Keepalived.
- Usuarios `firulais` para `.17` y `.22`: por la VIP, MariaDB ve la conexión desde el nodo con HAProxy.
- La app se cambia en NGINX (`fastcgi_param DB_HOST`), no en `~/app-dai`; y `server_name` suma la VIP para el balanceo web.
- La clave SST ya no está escrita en la guía (`CLAVE_SST`); el usuario SST se crea antes de arrancar el clúster, con `BINLOG MONITOR`.
- (30/11, al armarlo) AppArmor bloquea el SST: se desactiva el perfil `mariadbd` en los dos nodos; `60-galera.cnf` con dueño `root:mysql`; Keepalived en *unicast*; los datos están en `/var/lib/mariadb/`.
- El frontend web de HAProxy escucha solo en la VIP y en modo `http` (por `option httpchk`).
