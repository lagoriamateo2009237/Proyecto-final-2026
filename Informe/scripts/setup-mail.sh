#!/bin/bash
# SRV-MAIL (FIRULAIS) - CentOS Stream 10: correo con Postfix (SMTP) + Dovecot (IMAP), TLS, firewalld, fail2ban y SSH endurecido.
# Uso: sudo bash setup-mail.sh
#   Las contraseñas de las casillas se leen de /home/firulais/.mail-usuarios (líneas usuario:clave) y el archivo se borra.
set -euo pipefail
exec > >(tee /home/firulais/setup-mail.log) 2>&1
DOMINIO=firulais.local
HOST=srv-mail.$DOMINIO
IP=10.0.0.21
RED=10.0.0.0/24
USUARIOS="ventas soporte hermes"
PASSFILE=/home/firulais/.mail-usuarios
CRT=/etc/pki/tls/certs/srv-mail.crt
KEY=/etc/pki/tls/private/srv-mail.key

echo "== 1. Paquetes (repositorios BaseOS/AppStream + EPEL para fail2ban)"
dnf -y install epel-release || dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-10.noarch.rpm
dnf -y install postfix dovecot s-nail openssl rsyslog fail2ban traceroute bind-utils tar git python3-pip
systemctl enable --now rsyslog          # deja el registro del correo en /var/log/maillog

echo "== 2. Casillas de correo (usuarios del sistema sin consola)"
for u in $USUARIOS; do
  id "$u" >/dev/null 2>&1 || useradd --create-home --shell /sbin/nologin --comment "Casilla $u@$DOMINIO" "$u"
  install -d -m 700 -o "$u" -g "$u" /home/$u/Maildir /home/$u/Maildir/{cur,new,tmp}
done
if [ -f "$PASSFILE" ]; then
  cat "$PASSFILE" | chpasswd   # por tubería: SELinux no deja que chpasswd lea archivos del home
  shred -u "$PASSFILE"
fi
# Los avisos del sistema (root, postmaster) llegan al administrador
grep -q '^root:' /etc/aliases && sed -i 's/^#\?root:.*/root:\t\tfirulais/' /etc/aliases || echo -e "root:\t\tfirulais" >> /etc/aliases
newaliases

echo "== 3. Certificado TLS autofirmado"
if [ ! -f "$KEY" ]; then
  openssl req -x509 -nodes -newkey rsa:4096 -days 3650 \
    -subj "/C=AR/ST=Buenos Aires/O=FIRULAIS SRL/CN=$HOST" \
    -addext "subjectAltName=DNS:$HOST,IP:$IP" \
    -keyout "$KEY" -out "$CRT"
fi
chmod 600 "$KEY"; chmod 644 "$CRT"
openssl x509 -in "$CRT" -noout -subject -enddate

echo "== 4. Postfix (SMTP: recibe y entrega el correo)"
postconf -e \
  "myhostname = $HOST" \
  "mydomain = $DOMINIO" \
  'myorigin = $mydomain' \
  'inet_interfaces = all' \
  'inet_protocols = ipv4' \
  'mydestination = $myhostname, localhost.$mydomain, localhost, $mydomain' \
  "mynetworks = 127.0.0.0/8 $RED" \
  'home_mailbox = Maildir/' \
  'smtpd_banner = $myhostname ESMTP' \
  'message_size_limit = 20971520' \
  "smtpd_tls_cert_file = $CRT" \
  "smtpd_tls_key_file = $KEY" \
  'smtpd_tls_security_level = may' \
  'smtpd_tls_protocols = >=TLSv1.2' \
  'smtpd_sasl_type = dovecot' \
  'smtpd_sasl_path = private/auth' \
  'smtpd_relay_restrictions = permit_mynetworks, permit_sasl_authenticated, defer_unauth_destination' \
  'disable_vrfy_command = yes'
# Puerto 587 (submission): solo con TLS y usuario/contraseña
postconf -M "submission/inet=submission inet n - n - - smtpd"
postconf -P "submission/inet/syslog_name=postfix/submission" \
            "submission/inet/smtpd_tls_security_level=encrypt" \
            "submission/inet/smtpd_sasl_auth_enable=yes" \
            "submission/inet/smtpd_client_restrictions=permit_sasl_authenticated,reject" \
            "submission/inet/smtpd_relay_restrictions=permit_sasl_authenticated,reject"
postfix check

echo "== 5. Dovecot (IMAP: los clientes leen su casilla)"
cat > /etc/dovecot/local.conf <<EOF
# FIRULAIS - se carga después de conf.d/*.conf y pisa sus valores
protocols = imap
listen = *
mail_location = maildir:~/Maildir
disable_plaintext_auth = yes
auth_mechanisms = plain login
ssl = required
ssl_cert = <$CRT
ssl_key = <$KEY
ssl_min_protocol = TLSv1.2
# Postfix le pregunta a Dovecot si el usuario y la contraseña son válidos (SASL)
service auth {
  unix_listener /var/spool/postfix/private/auth {
    mode = 0660
    user = postfix
    group = postfix
  }
}
namespace inbox {
  mailbox Procesados {
    auto = subscribe
  }
}
EOF
doveconf -n >/dev/null

echo "== 6. Firewall (firewalld): SSH, SMTP 25, submission 587 e IMAPS 993"
systemctl enable --now firewalld
for s in ssh smtp smtp-submission imaps; do firewall-cmd --permanent --add-service=$s; done
firewall-cmd --reload
firewall-cmd --list-services

echo "== 7. SSH endurecido (root solo por consola)"
rm -f /etc/ssh/sshd_config.d/01-permitrootlogin.conf
cat > /etc/ssh/sshd_config.d/10-firulais.conf <<'EOF'
PermitRootLogin no
MaxAuthTries 3
LoginGraceTime 30
AllowUsers firulais
X11Forwarding no
EOF
sshd -t

echo "== 8. fail2ban (SSH, SMTP con contraseña e IMAP)"
cat > /etc/fail2ban/jail.d/firulais.local <<EOF
# 10.0.0.79 es la PC de administración: no se bloquea
[DEFAULT]
backend = systemd
bantime = 1h
findtime = 10m
maxretry = 5
ignoreip = 127.0.0.1/8 10.0.0.79

[sshd]
enabled = true

[postfix-sasl]
enabled = true

[dovecot]
enabled = true
EOF

echo "== 9. Servicios"
# SELinux: postfix check crea /var/lib/postfix con un contexto genérico; restorecon le devuelve el correcto
restorecon -R /var/lib/postfix /var/spool/postfix /etc/postfix /etc/dovecot "$CRT" "$KEY"
systemctl enable --now postfix dovecot fail2ban
systemctl restart sshd postfix dovecot fail2ban
sleep 2
systemctl is-active postfix dovecot fail2ban firewalld sshd
ss -ltnp | grep -E ':(22|25|587|993) ' || true
fail2ban-client status
echo "== Listo"
