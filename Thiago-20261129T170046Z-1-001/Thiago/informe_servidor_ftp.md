# Informe: Servidor FTP (SRV-FTP)

**Trabajo Final 2026 — FIRULAIS SRL** · 5º año Informática · Lic. Hugo Omar Arias
Punto de la consigna: **16** (instalar, configurar y poner en funcionamiento un servidor FTP).
Fecha: 24 de noviembre de 2026

---

## 1. Objetivo

FIRULAIS SRL necesita un lugar central para **intercambiar archivos** entre las oficinas (planillas, inventarios,
instaladores, respaldos). Para eso instalamos un **servidor FTP** sobre Ubuntu Server con **vsftpd**
(*Very Secure FTP Daemon*), el servidor FTP que trae Ubuntu en sus repositorios oficiales.

Como el FTP clásico manda el usuario, la contraseña y los archivos **sin cifrar** (cualquiera en la red podría
leerlos), lo configuramos como **FTPS**: el mismo FTP pero dentro de una conexión cifrada con **TLS**, igual que
la que usa un sitio `https`. Además:

1. Creamos un usuario **solo para FTP**, que no puede entrar a la consola del servidor.
2. Lo **enjaulamos** (*chroot*): solo ve su carpeta y no puede recorrer el resto del disco.
3. Prohibimos el acceso **anónimo** y el FTP **sin cifrar**.
4. Activamos el **firewall UFW** y **fail2ban**, que bloquea a quien prueba contraseñas.
5. Probamos subir y bajar archivos y verificamos que llegaran enteros.

---

## 2. Arquitectura

| Servidor | IP | Sistema operativo | Software | Función |
|---|---|---|---|---|
| **SRV-FTP** | 10.0.0.19 | Ubuntu Server 26.04.1 LTS | vsftpd 3.0.5, OpenSSH, UFW, fail2ban 1.1.0 | Intercambio de archivos por FTPS |

```mermaid
flowchart LR
    C["Cliente<br/>(FileZilla / curl)"] -- "Puerto 21: control (usuario, comandos)<br/>cifrado con TLS" --> F
    C -- "Puertos 40000-40100: datos (archivos)<br/>cifrado con TLS" --> F
    subgraph F["SRV-FTP · 10.0.0.19"]
        V["vsftpd"] --> J["/srv/ftp/ftpfirulais/archivos<br/>(jaula del usuario)"]
        U["UFW + fail2ban"]
    end
    A["Administrador<br/>(PuTTY / ssh)"] -- "Puerto 22: SSH" --> F
```

**¿Por qué dos tipos de puertos?** FTP usa una conexión de **control** (puerto 21) para el usuario y los
comandos, y abre **otra conexión** para cada archivo o listado. Usamos el **modo pasivo**: el servidor le dice al
cliente a qué puerto conectarse, dentro de un rango fijo (40000–40100) que abrimos en el firewall.

**Red.** El servidor es una máquina virtual de VirtualBox 7.2 con el adaptador en **modo puente** sobre la placa
Wi‑Fi, así tiene IP propia en la red como si fuera un equipo físico. Este servidor lo armamos en la red
`10.0.0.0/24` (puerta de enlace `10.0.0.1`); SRV-DB y SRV-WEB se armaron antes en otra red (`192.168.20.0/24`).
En la red definitiva de FIRULAIS solo hay que cambiar el archivo de netplan (ver 3.2).

---

## 3. Instalación del sistema operativo

### 3.1 Máquina virtual

| Parámetro | Valor |
|---|---|
| Nombre de la VM | SRVFTP |
| Memoria RAM | 1 GB (2 GB solo durante la instalación) |
| Procesadores | 2 |
| Disco | 25 GB (VDI dinámico) |
| Red | Adaptador 1 en modo puente (`wlan0`) |
| Imagen | `ubuntu-26.04.1-live-server-amd64.iso` |

En el instalador elegimos idioma español, nombre de equipo `srv-ftp`, usuario administrador `firulais` y marcamos
**Install OpenSSH server**.

### 3.2 IP fija (punto 16.b)

El instalador deja la IP por DHCP. La cambiamos por una fija con **netplan**, en `/etc/netplan/60-firulais.yaml`:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      dhcp6: false
      addresses: [10.0.0.19/24]
      routes:
        - to: default
          via: 10.0.0.1
      nameservers:
        addresses: [10.0.0.1, 8.8.8.8]
```

```bash
sudo chmod 600 /etc/netplan/60-firulais.yaml
sudo netplan apply
ip -br -4 a     # enp0s3  UP  10.0.0.19/24
ip r            # default via 10.0.0.1 dev enp0s3 proto static
```

| Dato | Valor |
|---|---|
| Dirección IP | 10.0.0.19 / 24 (máscara 255.255.255.0) |
| Puerta de enlace | 10.0.0.1 |
| DNS | 10.0.0.1 y 8.8.8.8 |

### 3.3 Pruebas de conectividad y trazado de IP (punto 16.c)

Desde el servidor hacia la PC de administración (10.0.0.79):

![Nombre del equipo, IP fija, ruta por defecto y ping exitoso a la PC de administración](img-servidores/ftp-01-red-y-ping.png)

Trazado de la ruta hasta Internet (`tracepath -n 8.8.8.8`): el primer salto es la puerta de enlace 10.0.0.1, el
segundo es el módem del proveedor y desde ahí sigue por la red del proveedor.

![Trazado de IP desde SRV-FTP hacia 8.8.8.8](img-servidores/ftp-06-traza.png)

Desde la PC de administración hacia el servidor:

```text
$ ping -c4 10.0.0.19
4 paquetes transmitidos, 4 recibidos, 0% packet loss
rtt min/avg/max/mdev = 0.400/0.458/0.494/0.037 ms
```

Los dos equipos están en la **misma red** (un solo salto y TTL 64), por eso el tiempo de respuesta es menor a 1 ms.

### 3.4 Usuario root (punto 16.d)

Ubuntu trae el usuario **root bloqueado**: se administra con `sudo`. Para habilitarlo se le pone una contraseña
desde la consola del servidor:

```bash
sudo passwd root        # pide la contraseña nueva dos veces
su -                    # prueba: entrar como root
whoami                  # root
exit
```

Por seguridad, root **solo puede entrar por la consola**: por SSH está prohibido (ver 3.5).

Hecho el 26/11/2026 desde la consola de la VM (`passwd: contraseña actualizada correctamente`, `su -` → `root`). Captura: `img-servidores/ftp-07-root-consola.png`.

> **Nota (26/11):** ese día el disco de SRV-FTP pasó a solo lectura porque estaba prendido a la vez que la instalación de Hermes en SRV-MAIL, sobre el mismo HDD. Se reparó arrancando con `fsck.mode=force fsck.repair=yes` desde GRUB: no se perdieron archivos (`/lost+found` vacío, `dpkg --audit` sin errores) y la prueba FTPS de subida y bajada dio OK.

### 3.5 SSH (punto 16.e)

OpenSSH quedó instalado desde el instalador. Lo reforzamos con el archivo
`/etc/ssh/sshd_config.d/10-firulais.conf`:

```text
PermitRootLogin no      # root no entra por SSH (solo por consola)
MaxAuthTries 3          # 3 intentos de contraseña por conexión
LoginGraceTime 30       # 30 s para iniciar sesión
AllowUsers firulais     # solo el usuario administrador puede entrar por SSH
X11Forwarding no
```

```bash
sudo sshd -t                 # verifica que la configuración no tenga errores
sudo systemctl restart ssh
```

### 3.6 Administración remota desde Windows con PuTTY (punto 16.f)

1. Descargar PuTTY desde <https://www.putty.org> e instalarlo.
2. En **Session**: *Host Name* `10.0.0.19`, *Port* `22`, *Connection type* **SSH**. En *Saved Sessions* escribir
   `SRV-FTP` y **Save**.
3. **Open**. La primera vez PuTTY muestra la huella (*fingerprint*) del servidor: **Accept**.
4. `login as:` `firulais` y la contraseña del usuario.
5. Probar: `hostname`, `ip -br a`, `systemctl status vsftpd`.

> 📷 *Capturas pendientes (desde la PC con Windows):* configuración de la sesión en PuTTY, aviso de la huella y
> sesión iniciada con `systemctl status vsftpd`.

---

## 4. Instalación y configuración del servidor FTP (punto 16.g)

Todo se hizo con un script (`setup-ftp.sh`) para que se pueda repetir igual en otro servidor. Estos son sus pasos.

### 4.1 Paquetes

```bash
sudo apt update
sudo apt install vsftpd fail2ban openssl ufw
```

### 4.2 Usuario solo para FTP

```bash
# /usr/sbin/nologin: puede usar FTP pero NO abrir una consola
echo /usr/sbin/nologin | sudo tee -a /etc/shells     # vsftpd solo acepta shells de esta lista
sudo useradd --create-home --home-dir /srv/ftp/ftpfirulais --shell /usr/sbin/nologin ftpfirulais
sudo passwd ftpfirulais
```

### 4.3 Jaula (chroot)

vsftpd exige que la raíz de la jaula **no se pueda modificar** (si el usuario pudiera escribir ahí, podría
escaparse). Por eso la raíz es de `root` y el usuario trabaja en la subcarpeta `archivos`:

```bash
sudo chown root:root /srv/ftp/ftpfirulais
sudo chmod 755 /srv/ftp/ftpfirulais
sudo install -d -m 755 -o ftpfirulais -g ftpfirulais /srv/ftp/ftpfirulais/archivos
echo ftpfirulais | sudo tee /etc/vsftpd.userlist      # lista blanca: solo este usuario entra por FTP
```

### 4.4 Certificado TLS

Generamos un certificado **autofirmado** (RSA de 4096 bits, válido 10 años). En una empresa con dominio propio se
reemplaza por uno de una autoridad certificante.

```bash
sudo openssl req -x509 -nodes -newkey rsa:4096 -days 3650 \
  -subj "/C=AR/ST=Buenos Aires/O=FIRULAIS SRL/CN=srv-ftp" \
  -addext "subjectAltName=IP:10.0.0.19,DNS:srv-ftp" \
  -keyout /etc/ssl/private/vsftpd.key -out /etc/ssl/certs/vsftpd.crt
sudo chmod 600 /etc/ssl/private/vsftpd.key
```

### 4.5 Archivo `/etc/vsftpd.conf`

Guardamos el original como `/etc/vsftpd.conf.orig` y escribimos uno nuevo:

| Opción | Valor | Para qué sirve |
|---|---|---|
| `anonymous_enable` | NO | Nadie entra sin usuario y contraseña |
| `local_enable` / `write_enable` | YES | Los usuarios del sistema pueden entrar y subir archivos |
| `userlist_enable` + `userlist_deny=NO` | YES / NO | **Lista blanca**: solo entran los de `/etc/vsftpd.userlist` |
| `chroot_local_user` | YES | Cada usuario queda encerrado en su carpeta |
| `local_root` | `/srv/ftp/$USER` | Carpeta de cada usuario |
| `hide_ids` | YES | En los listados no se ven los nombres reales de los dueños |
| `ssl_enable` | YES | Activa TLS |
| `force_local_logins_ssl` / `force_local_data_ssl` | YES | **Obliga** a cifrar la contraseña y los archivos |
| `ssl_tlsv1_2` / `ssl_tlsv1_3` | YES | Solo versiones modernas de TLS (SSLv2, SSLv3 y TLS 1.0 apagados) |
| `ssl_ciphers` | HIGH | Solo cifrados fuertes |
| `pasv_min_port` / `pasv_max_port` | 40000 / 40100 | Rango del modo pasivo |
| `max_clients` / `max_per_ip` | 20 / 5 | Límite de conexiones |
| `max_login_fails` / `delay_failed_login` | 3 / 3 s | Frena a quien prueba contraseñas |
| `idle_session_timeout` | 300 | Corta sesiones inactivas a los 5 minutos |
| `xferlog_enable` + `vsftpd_log_file` | YES / `/var/log/vsftpd.log` | Registro de accesos y transferencias |
| `ftpd_banner` | FIRULAIS SRL - Servidor FTP… | Mensaje de bienvenida |

```bash
sudo systemctl enable vsftpd
sudo systemctl restart vsftpd
```

![Configuración activa de vsftpd (sin comentarios)](img-servidores/ftp-03-vsftpd-conf.png)

### 4.6 Firewall UFW

```bash
sudo ufw allow OpenSSH
sudo ufw allow 21/tcp comment 'FTP control (FTPS explicito)'
sudo ufw allow 40000:40100/tcp comment 'FTP pasivo'
sudo ufw --force enable
```

Todo lo que no está en la lista queda **bloqueado** (política *deny incoming*).

### 4.7 fail2ban

fail2ban lee los registros y, si una IP falla **5 veces en 10 minutos**, la bloquea **30 minutos**. Archivo
`/etc/fail2ban/jail.d/firulais.local`:

```ini
[DEFAULT]
bantime  = 30m
findtime = 10m
maxretry = 5

[sshd]
enabled = true
backend = systemd

[vsftpd]
enabled = true
port    = ftp,ftp-data,ftps,ftps-data,40000:40100
logpath = /var/log/vsftpd.log
```

![Servicios activos y puertos 21 y 22 en escucha](img-servidores/ftp-02-servicios.png)

![Reglas del firewall UFW y estado de fail2ban](img-servidores/ftp-04-ufw-fail2ban.png)

---

## 5. Pruebas (punto 16.i)

Las pruebas se hicieron desde la PC de administración (10.0.0.79) con **curl**, que soporta FTPS. La opción
`--ssl-reqd` exige TLS y `-k` acepta el certificado autofirmado.

| # | Prueba | Comando (resumido) | Resultado |
|---|---|---|---|
| 1 | Listar la carpeta | `curl --ssl-reqd -k --user ftpfirulais ftp://10.0.0.19/archivos/` | ✅ Muestra `bienvenida.txt` |
| 2 | **Subir** un archivo de 2 MB y un `.txt` | `curl … -T prueba-subida.bin ftp://10.0.0.19/archivos/` | ✅ Aparecen en el listado |
| 3 | **Bajar** el archivo | `curl … -o bajada.bin ftp://10.0.0.19/archivos/prueba-subida.bin` | ✅ Descargado |
| 4 | ¿Llegó entero? | `sha256sum prueba-subida.bin bajada.bin` | ✅ Huellas iguales (`6e2e0e1f…`) |
| 5 | FTP **sin cifrar** | `curl --user ftpfirulais ftp://10.0.0.19/` | ✅ Rechazado: `530` |
| 6 | Usuario **anónimo** | `curl --ssl-reqd -k ftp://10.0.0.19/` | ✅ Rechazado: `530` |
| 7 | Usuario del sistema (`firulais`) por FTP | `curl … --user firulais ftp://10.0.0.19/` | ✅ Rechazado: `530` (no está en la lista blanca) |
| 8 | Salir de la jaula | `curl … ftp://10.0.0.19/%2Fetc/` | ✅ `Server denied you to change to the given directory` |
| 9 | Cifrado | `openssl s_client -starttls ftp -connect 10.0.0.19:21` | ✅ `TLSv1.3`, `TLS_AES_256_GCM_SHA384`, `CN=srv-ftp` |
| 10 | fail2ban | 6 inicios de sesión con contraseña incorrecta | ✅ La IP 10.0.0.79 quedó **bloqueada** |

Resultado de la prueba 10 (después la desbloqueamos con `sudo fail2ban-client set vsftpd unbanip 10.0.0.79`):

```text
Status for the jail: vsftpd
|- Filter
|  |- Total failed:     6
`- Actions
   |- Currently banned: 1
   |- Total banned:     1
   `- Banned IP list:   10.0.0.79
```

En el servidor, la jaula con los archivos subidos y el registro de accesos (`OK LOGIN`, `FAIL LOGIN`):

![Jaula del usuario, archivos subidos y registro de vsftpd](img-servidores/ftp-05-jaula-y-log.png)

---

## 6. Cliente FTP en Windows: FileZilla (puntos 16.h y 16.i)

1. Descargar **FileZilla Client** desde <https://filezilla-project.org> (el *Client*, no el *Server*) e instalarlo.
2. **Archivo → Gestor de sitios → Nuevo sitio** → nombre `SRV-FTP FIRULAIS`:
   - Protocolo: **FTP – Protocolo de transferencia de archivos**
   - Servidor: `10.0.0.19` · Puerto: `21`
   - Cifrado: **Requiere FTP explícito sobre TLS**
   - Modo de acceso: **Normal** · Usuario: `ftpfirulais` · Contraseña: la del usuario FTP
   - Pestaña *Opciones de transferencia*: modo **Pasivo**
3. **Conectar**. Aparece el certificado del servidor (*FIRULAIS SRL, srv-ftp*): tildar *Confiar siempre en este
   certificado* y **Aceptar**. Es el aviso normal de un certificado autofirmado.
4. A la derecha se ve `/` con la carpeta `archivos`. **Subir:** arrastrar un archivo de la izquierda (PC) a
   `archivos`. **Bajar:** arrastrar un archivo de la derecha a una carpeta de la PC.
5. En el panel de mensajes tiene que aparecer `Conexión TLS establecida` y `Transferencia de archivos exitosa`.

> 📷 *Capturas pendientes (desde la PC con Windows):* gestor de sitios, aviso del certificado, conexión con el
> mensaje `Conexión TLS establecida`, subida y bajada exitosas.

---

## 7. Problemas encontrados y soluciones

| Problema | Causa | Solución |
|---|---|---|
| `apt update` fallaba con un error de `file:/cdrom` | El instalador dejó la ISO de Ubuntu como fuente de paquetes y la ISO ya no estaba puesta | Movimos `/etc/apt/sources.list.d/cdrom.sources` a `/root/` como respaldo |
| vsftpd y fail2ban quedaron instalados pero sin configurar (`iU` en `dpkg -l`) | La instalación se cortó cuando se apagó la VM | `sudo dpkg --configure -a` y volvimos a correr el script |
| El cambio de red de la PC (de `192.168.20.0/24` a `10.0.0.0/24`) | La PC se conectó a otra red Wi‑Fi | Le dimos a SRV-FTP una IP de la red nueva (10.0.0.19) con netplan |
| El primer intento de conexión SSH tardaba y daba *timeout* | El servidor todavía estaba arrancando servicios | Esperar a que termine el arranque |
| Los símbolos salían cambiados en la consola | La consola estaba con teclado en español | `sudo loadkeys us` (o `sudo loadkeys es` para volver) |
| La consola se ponía en negro | El protector de pantalla de la consola de Linux | Apretar una tecla. No afecta al servidor |

---

## 8. Comandos útiles

```bash
systemctl status vsftpd                      # estado del servicio
sudo systemctl restart vsftpd                # reiniciar después de cambiar vsftpd.conf
sudo tail -f /var/log/vsftpd.log             # ver accesos en vivo
sudo fail2ban-client status vsftpd           # IPs bloqueadas
sudo fail2ban-client set vsftpd unbanip IP   # desbloquear una IP
sudo ufw status verbose                      # reglas del firewall
sudo ss -tlnp | grep -E ':(21|22) '          # puertos en escucha
# Agregar otro usuario FTP:
sudo useradd -d /srv/ftp/NOMBRE -s /usr/sbin/nologin NOMBRE && sudo passwd NOMBRE
sudo install -d -o root -g root -m 755 /srv/ftp/NOMBRE
sudo install -d -o NOMBRE -g NOMBRE -m 755 /srv/ftp/NOMBRE/archivos
echo NOMBRE | sudo tee -a /etc/vsftpd.userlist
```

---

## 9. Conclusión

SRV-FTP quedó funcionando como un servidor de archivos **seguro**: todo viaja cifrado con TLS 1.3, cada usuario
está encerrado en su carpeta, no hay acceso anónimo, el firewall solo deja pasar SSH y FTP, y fail2ban bloquea
a quien intenta adivinar contraseñas. Comprobamos que los archivos suben y bajan **sin cambios** (misma huella
SHA-256). Para sumar usuarios solo hay que crearlos y agregarlos a la lista blanca.

---

## Glosario

| Término | Significado |
|---|---|
| **FTP** | *File Transfer Protocol*: protocolo para subir y bajar archivos entre equipos |
| **FTPS** | FTP dentro de una conexión cifrada con TLS |
| **vsftpd** | *Very Secure FTP Daemon*: servidor FTP de Linux |
| **TLS** | Protocolo que cifra la comunicación (el mismo de `https`) |
| **Certificado autofirmado** | Certificado creado por el propio servidor, sin una autoridad certificante |
| **Chroot (jaula)** | Encierra al usuario en una carpeta: para él, esa carpeta es la raíz del disco |
| **Modo pasivo** | El cliente abre la conexión de datos hacia un puerto que le indica el servidor |
| **UFW** | *Uncomplicated Firewall*: firewall de Ubuntu |
| **fail2ban** | Programa que bloquea las IP que fallan muchas veces al iniciar sesión |
| **SHA-256** | Función que calcula una “huella” de un archivo: si cambia un solo byte, cambia la huella |
| **netplan** | Herramienta de Ubuntu para configurar la red con archivos YAML |
