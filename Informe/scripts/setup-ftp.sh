#!/bin/bash
# SRV-FTP (FIRULAIS) - vsftpd con FTPS obligatorio, usuario enjaulado, UFW, fail2ban y SSH endurecido.
# Uso: sudo bash setup-ftp.sh   (la contraseña del usuario FTP se lee de /home/firulais/.ftp.pass y se borra)
set -euo pipefail
exec > >(tee /home/firulais/setup-ftp.log) 2>&1
FTPUSER=ftpfirulais
PASSFILE=/home/firulais/.ftp.pass
IP=10.0.0.19
APT="apt-get -y -o DPkg::Lock::Timeout=600"

echo "== 1. Paquetes"
export DEBIAN_FRONTEND=noninteractive
# El instalador dejó la ISO como repositorio: sin el CD puesto apt update falla
[ -f /etc/apt/sources.list.d/cdrom.sources ] && mv /etc/apt/sources.list.d/cdrom.sources /root/cdrom.sources.bak
$APT update
$APT install vsftpd fail2ban openssl ufw

echo "== 2. Usuario FTP sin acceso a consola"
grep -qx /usr/sbin/nologin /etc/shells || echo /usr/sbin/nologin >> /etc/shells
id "$FTPUSER" >/dev/null 2>&1 || useradd --create-home --home-dir /srv/ftp/$FTPUSER --shell /usr/sbin/nologin "$FTPUSER"
if [ -f "$PASSFILE" ]; then
  echo "$FTPUSER:$(cat "$PASSFILE")" | chpasswd
  shred -u "$PASSFILE"
fi

echo "== 3. Jaula (chroot) /srv/ftp/$FTPUSER"
J=/srv/ftp/$FTPUSER
chown root:root "$J"; chmod 755 "$J"
find "$J" -mindepth 1 -maxdepth 1 -name '.*' -exec rm -rf {} +   # .bashrc/.profile de skel: no hacen falta
install -d -m 755 -o "$FTPUSER" -g "$FTPUSER" "$J/archivos"
[ -f "$J/archivos/bienvenida.txt" ] || {
  echo "Servidor FTP de FIRULAIS SRL - carpeta de intercambio de archivos." > "$J/archivos/bienvenida.txt"
  chown "$FTPUSER:$FTPUSER" "$J/archivos/bienvenida.txt"; }
echo "$FTPUSER" > /etc/vsftpd.userlist

echo "== 4. Certificado TLS autofirmado"
if [ ! -f /etc/ssl/private/vsftpd.key ]; then
  openssl req -x509 -nodes -newkey rsa:4096 -days 3650 \
    -subj "/C=AR/ST=Buenos Aires/O=FIRULAIS SRL/CN=srv-ftp" \
    -addext "subjectAltName=IP:$IP,DNS:srv-ftp" \
    -keyout /etc/ssl/private/vsftpd.key -out /etc/ssl/certs/vsftpd.crt
fi
chmod 600 /etc/ssl/private/vsftpd.key; chmod 644 /etc/ssl/certs/vsftpd.crt
openssl x509 -in /etc/ssl/certs/vsftpd.crt -noout -subject -enddate

echo "== 5. vsftpd.conf"
[ -f /etc/vsftpd.conf.orig ] || cp /etc/vsftpd.conf /etc/vsftpd.conf.orig
# Opciones de versión TLS: solo las que esta versión de vsftpd conoce (una opción desconocida no deja arrancar)
TLSOPTS="ssl_sslv2=NO
ssl_sslv3=NO
ssl_tlsv1=NO"
for o in ssl_tlsv1_1:NO ssl_tlsv1_2:YES ssl_tlsv1_3:YES; do
  if grep -aq "${o%%:*}" /usr/sbin/vsftpd; then TLSOPTS="$TLSOPTS
${o%%:*}=${o##*:}"; fi
done
cat > /etc/vsftpd.conf <<EOF
# ===== FIRULAIS SRL - SRV-FTP ($IP) =====
# Original del paquete en /etc/vsftpd.conf.orig
listen=YES
listen_ipv6=NO

# --- Acceso: nada de anónimos, solo usuarios de la lista blanca
anonymous_enable=NO
local_enable=YES
write_enable=YES
local_umask=022
pam_service_name=vsftpd
userlist_enable=YES
userlist_deny=NO
userlist_file=/etc/vsftpd.userlist

# --- Jaula: cada usuario queda encerrado en /srv/ftp/<usuario>
chroot_local_user=YES
allow_writeable_chroot=NO
user_sub_token=\$USER
local_root=/srv/ftp/\$USER
secure_chroot_dir=/var/run/vsftpd/empty
hide_ids=YES

# --- Cifrado obligatorio (FTPS explícito, AUTH TLS en el puerto 21)
ssl_enable=YES
rsa_cert_file=/etc/ssl/certs/vsftpd.crt
rsa_private_key_file=/etc/ssl/private/vsftpd.key
allow_anon_ssl=NO
force_local_logins_ssl=YES
force_local_data_ssl=YES
require_ssl_reuse=YES
ssl_ciphers=HIGH
$TLSOPTS

# --- Modo pasivo con rango fijo (abierto en el firewall)
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=40100
connect_from_port_20=NO

# --- Límites contra abusos
max_clients=20
max_per_ip=5
max_login_fails=3
delay_failed_login=3
idle_session_timeout=300
data_connection_timeout=120

# --- Registro (lo usa fail2ban)
xferlog_enable=YES
xferlog_std_format=NO
dual_log_enable=YES
vsftpd_log_file=/var/log/vsftpd.log
xferlog_file=/var/log/xferlog
use_localtime=YES
dirmessage_enable=NO
ftpd_banner=FIRULAIS SRL - Servidor FTP. Acceso solo para usuarios autorizados.
EOF
touch /var/log/vsftpd.log
systemctl enable vsftpd
systemctl restart vsftpd
sleep 1
systemctl is-active vsftpd

echo "== 6. SSH endurecido"
cat > /etc/ssh/sshd_config.d/10-firulais.conf <<'EOF'
# FIRULAIS: root no entra por SSH (solo por consola), solo el usuario administrador
PermitRootLogin no
MaxAuthTries 3
LoginGraceTime 30
AllowUsers firulais
X11Forwarding no
EOF
sshd -t
systemctl restart ssh

echo "== 7. Firewall UFW"
ufw allow OpenSSH
ufw allow 21/tcp comment 'FTP control (FTPS explicito)'
ufw allow 40000:40100/tcp comment 'FTP pasivo'
ufw --force enable
ufw status verbose

echo "== 8. fail2ban"
cat > /etc/fail2ban/jail.d/firulais.local <<'EOF'
[DEFAULT]
bantime  = 30m
findtime = 10m
maxretry = 5
ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true
backend = systemd

[vsftpd]
enabled = true
backend = auto
port    = ftp,ftp-data,ftps,ftps-data,40000:40100
logpath = /var/log/vsftpd.log
EOF
systemctl enable fail2ban
systemctl restart fail2ban
sleep 3
fail2ban-client status

echo "== 9. Resumen"
ss -tlnp | grep -E ':(21|22)\s'
systemctl is-active vsftpd ssh fail2ban
echo SETUP-FTP-OK
