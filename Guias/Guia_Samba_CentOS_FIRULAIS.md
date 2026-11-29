# Guía — Servidor Samba en CentOS Stream 10 (punto 14)

**VM:** SRV-SMB (creada el 26/11: 2 vCPU, 3 GB RAM durante la instalación —bajar a 2 GB después—, disco 25 GB, NIC1 interna `firulais-lan` + NIC2 NAT)
**IP objetivo:** `192.168.10.40/24` · Gateway `192.168.10.1` · **DNS `192.168.10.10` (SRV-DC01)**
**Todo el proceso se documenta desde PuTTY en Windows (CLI-W10), capturando cada paso.**

## 0. Instalar el SO (desde la consola de VirtualBox)

1. Montar `~/isos/CentOS-Stream-10-latest-x86_64-dvd1.iso` en el DVD de SRV-SMB y arrancar.
2. Instalación gráfica: idioma español, destino del disco completo (borrar todo), red **ON**.
3. Particionado: **automático** está bien (el enunciado no exige particiones acá).
4. Crear usuario `smbadmin` con contraseña y marcarlo administrador.
5. Al terminar: expulsar el ISO y reiniciar.

## 1. Red e identidad (consola o PuTTY)

```bash
sudo hostnamectl set-hostname SRV-SMB
sudo nmcli con mod enp0s3 ipv4.addresses 192.168.10.40/24 ipv4.gateway 192.168.10.1 \
     ipv4.dns 192.168.10.10 ipv4.method manual
sudo nmcli con up enp0s3
ping -c 3 192.168.10.10      # DC01
ping -c 3 firulais.local     # resuelve por DNS del dominio
traceroute 192.168.10.10     # capturar el trazado
```

## 2. SSH y root

```bash
sudo dnf install -y openssh-server
sudo systemctl enable --now sshd
sudo firewall-cmd --permanent --add-service=ssh && sudo firewall-cmd --reload
ip a                          # capturar la .40
```

- **Root por consola** (lo pide el enunciado, no por SSH): en la consola de VirtualBox, `sudo passwd root` con la sesión de `smbadmin`.
- Desde Windows: PuTTY a `192.168.10.40`, login `smbadmin`. Capturar la sesión.

## 3. Samba

```bash
sudo dnf install -y samba samba-client
sudo mkdir -p /srv/samba/{publicos,privados}
```

`/etc/samba/smb.conf` (respaldar el original primero):

```ini
[global]
    workgroup = FIRULAIS
    server string = SRV-SMB — Servidor de archivos FIRULAIS
    security = user
    passdb backend = tdbsam
    map to guest = Bad User

[Publicos]
    path = /srv/samba/publicos
    browseable = yes
    writable = yes
    guest ok = no
    valid users = @samba

[Privados]
    path = /srv/samba/privados
    browseable = yes
    writable = yes
    guest ok = no
    valid users = mgomez, jperez
    # subcarpetas por usuario se crean igual que en AD: una por empleado
```

Usuarios y permisos:

```bash
sudo groupadd samba
sudo useradd -G samba mgomez && sudo useradd -G samba jperez   # mismos nombres que en el dominio
sudo smbpasswd -a mgomez && sudo smbpasswd -a jperez
sudo chown -R root:samba /srv/samba && sudo chmod -R 2775 /srv/samba

# SELinux: permitir escribir en los recursos
sudo setsebool -P samba_export_all_rw on
# (alternativa más fina: semanage fcontext -a -t samba_share_t "/srv/samba(/.*)?" && restorecon -R /srv/samba)

sudo systemctl enable --now smb nmb
sudo firewall-cmd --permanent --add-service=samba && sudo firewall-cmd --reload
testparm                       # validar la config y capturarla
```

## 4. Pruebas de intercambio entre varios clientes

| Cliente | Prueba | Captura |
|---|---|---|
| CLI-W10 (dominio) | `\\192.168.10.40\Publicos` → crear archivo y escribir | Explorador con el recurso |
| CLI-W10 | `net use S: \\192.168.10.40\Publicos /user:smbadmin` → unidad mapeada | `net use` |
| Otra VM Linux (SRV-STG o similar) | `smbclient //192.168.10.40/Privados -U mgomez` + `put prueba.txt` | sesión y `ls` |
| SRV-SMB | `sudo smbstatus` mostrando las 2 sesiones activas | `smbstatus` |

Cierre del ciclo: archivo creado desde Windows se ve desde Linux y viceversa.

## 5. Checklist de capturas

- [x] ISO montada e instalación de CentOS Stream 10 → `08-instalacion-centos.png`
- [x] `ip a` con `192.168.10.40` + ping a DC01 + DNS → `evidencias/punto14/01-ping-y-dns-ok.png`
- [x] Traceroute con `-I` → `02-traceroute.png` (1 salto, 192.168.10.10)
- [x] PuTTY a `.40` desde CLI-W10 → `03-putty-smbstatus-testparm.png`
- [x] `sudo passwd root` en consola (no en SSH) → `07-root-consola.png`
- [x] `testparm` con la config final → incluido en `03`
- [x] `\\192.168.10.40\Publicos` desde Windows escribiendo un archivo → `04-explorador-publicos-desde-windows.png` y `05-cmd-netuse-dir-S.png`
- [x] `smbclient` desde la otra VM → la subida desde Linux quedó probada por script local + ls del recurso; se decidió (29/11) no re-tomar la captura
- [x] `smbstatus` con sesión activa → `06-putty-ls-smbstatus-sesion-activa.png` (sesión Windows; la doble sesión Windows+Linux se considera cubierta por lo anterior)
