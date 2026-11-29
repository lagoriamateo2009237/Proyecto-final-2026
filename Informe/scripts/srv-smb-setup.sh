#!/usr/bin/env bash
# ============================================================
# SRV-SMB — Samba en CentOS Stream 10 · Trabajo Final FIRULAIS
# Se ejecuta UNA VEZ con:  curl -o /tmp/s.sh http://10.0.2.2:8000/srv_smb_setup.sh
#                          sudo bash /tmp/s.sh
# Pide 2 contraseñas (Samba para mgomez y jperez) y el resto es automático.
# ============================================================
set -euo pipefail

if [ "$EUID" -ne 0 ]; then echo "Corré con sudo: sudo bash $0"; exit 1; fi

echo "=== [1/7] Nombre y red (LAN del dominio) ==="
hostnamectl set-hostname SRV-SMB
NIC=$(ip -o link | awk -F': ' '/enp0s3/{print $2; exit}')
NIC=${NIC:-enp0s3}
nmcli con mod "$NIC" ipv4.addresses 192.168.10.40/24 ipv4.gateway 192.168.10.1 \
     ipv4.dns 192.168.10.10 ipv4.method manual
nmcli con up "$NIC" >/dev/null && echo "  $NIC = 192.168.10.40/24 (gateway .1 pendiente de pfSense, DNS = DC01)"

echo "=== [2/7] SSH + firewall ==="
systemctl enable --now sshd >/dev/null 2>&1 || systemctl restart sshd
firewall-cmd --permanent --add-service=ssh >/dev/null && firewall-cmd --reload >/dev/null
echo "  sshd activo, servicio ssh abierto"

echo "=== [3/7] Repositorio local (DVD de instalación) ==="
if [ -b /dev/sr0 ]; then
  mkdir -p /mnt/dvd && mount -o ro /dev/sr0 /mnt/dvd 2>/dev/null || true
  if [ -d /mnt/dvd/BaseOS ]; then
    cat > /etc/yum.repos.d/dvd.repo <<EOF
[dvd-baseos]
name=CentOS Stream 10 - BaseOS (DVD)
baseurl=file:///mnt/dvd/BaseOS
enabled=1
gpgcheck=0

[dvd-appstream]
name=CentOS Stream 10 - AppStream (DVD)
baseurl=file:///mnt/dvd/AppStream
enabled=1
gpgcheck=0
EOF
    echo "  dvd.repo creado (instalación offline, gpgcheck=0 solo en el lab)"
  fi
fi

echo "=== [4/7] Instalando Samba ==="
dnf install -y samba samba-client traceroute >/dev/null
echo "  $(smbd --version)"

echo "=== [5/7] Recursos compartidos ==="
mkdir -p /srv/samba/{publicos,privados}
cp -n /etc/samba/smb.conf /etc/samba/smb.conf.orig 2>/dev/null || true
cat > /etc/samba/smb.conf <<'EOF'
[global]
    workgroup = FIRULAIS
    server string = SRV-SMB - Servidor de archivos FIRULAIS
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
EOF
groupadd -f samba
id mgomez  &>/dev/null || useradd -G samba mgomez
id jperez  &>/dev/null || useradd -G samba jperez
chown -R root:samba /srv/samba && chmod -R 2775 /srv/samba

echo "=== [6/7] Contraseñas Samba (las pide una por una) ==="
read -rsp "Contraseña Samba para mgomez: " P1; echo
printf '%s\n%s\n' "$P1" "$P1" | smbpasswd -s -a mgomez >/dev/null
read -rsp "Contraseña Samba para jperez: " P2; echo
printf '%s\n%s\n' "$P2" "$P2" | smbpasswd -s -a jperez >/dev/null
setsebool -P samba_export_all_rw on
systemctl enable --now smb nmb >/dev/null 2>&1
firewall-cmd --permanent --add-service=samba >/dev/null && firewall-cmd --reload >/dev/null
echo "prueba desde SRV-SMB $(date)" > /srv/samba/publicos/leeme.txt
testparm -s 2>/dev/null || true
PASSWD="$P2" smbclient //localhost/Publicos -U jperez -c 'ls' 2>/dev/null && echo "  smbclient OK (jperez vio Publicos)"
unset P1 P2

echo
echo "=== LISTO. Ahora, desde CLI-W10 (PuTTY ya no es necesario para esto): ==="
echo "  1) Explorador:  \\\\192.168.10.40\\Publicos   → usuario mgomez, crear un archivo"
echo "  2) net use S: \\\\192.168.10.40\\Publicos /user:mgomez"
echo "  3) En este servidor (PuTTY a 192.168.10.40, ya funciona): smbstatus"
echo "Capturá cada paso (checklist de la guía, sección 5)."
