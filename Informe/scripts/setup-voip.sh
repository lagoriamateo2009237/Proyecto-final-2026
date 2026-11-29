#!/bin/bash
# SRV-VOIP (FIRULAIS) - Asterisk con PJSIP: 3 internos, buzón de voz, eco, CDR, UFW y fail2ban.
# Uso: sudo bash setup-voip.sh   (lee /home/firulais/.internos con "interno clave pin" y lo borra al final)
set -euo pipefail
exec > >(tee /home/firulais/setup-voip.log) 2>&1
IP=10.0.0.20
RED=10.0.0.0/24
DATOS=/home/firulais/.internos
APT="apt-get -y -o DPkg::Lock::Timeout=600"
export DEBIAN_FRONTEND=noninteractive

echo "== 1. Paquetes"
[ -f /etc/apt/sources.list.d/cdrom.sources ] && mv /etc/apt/sources.list.d/cdrom.sources /root/cdrom.sources.bak
$APT update
$APT install asterisk asterisk-core-sounds-es asterisk-core-sounds-en ufw fail2ban
asterisk -V

echo "== 2. Configuración original a /etc/asterisk.orig"
[ -d /etc/asterisk.orig ] || cp -a /etc/asterisk /etc/asterisk.orig

declare -A NOMBRE=( [101]="Gerencia" [102]="Administracion" [103]="Sistemas" )
[ -f "$DATOS" ] || { echo "Falta $DATOS"; exit 1; }

echo "== 3. pjsip.conf (internos SIP)"
{
cat <<EOF
; ===== FIRULAIS SRL - SRV-VOIP ($IP) =====
[global]
type=global
user_agent=FIRULAIS-PBX

[transport-udp]
type=transport
protocol=udp
bind=0.0.0.0:5060

; Plantillas comunes a todos los internos
[interno-endpoint](!)
type=endpoint
context=internos
disallow=all
allow=ulaw,alaw,gsm
direct_media=no
rtp_symmetric=yes
force_rport=yes
rewrite_contact=yes
dtmf_mode=rfc4733
language=es

[interno-aor](!)
type=aor
max_contacts=2
remove_existing=yes
qualify_frequency=60

[interno-auth](!)
type=auth
auth_type=userpass
EOF
while read -r ext clave pin; do
cat <<EOF

; --- Interno $ext (${NOMBRE[$ext]})
[$ext](interno-endpoint)
auth=$ext
aors=$ext
callerid="${NOMBRE[$ext]}" <$ext>
mailboxes=$ext@firulais

[$ext](interno-auth)
username=$ext
password=$clave

[$ext](interno-aor)
EOF
done < "$DATOS"
} > /etc/asterisk/pjsip.conf

echo "== 4. voicemail.conf (buzones)"
{
cat <<'EOF'
[general]
format=wav49|wav
maxmsg=50
maxsecs=180
minsecs=2

[firulais]
EOF
while read -r ext clave pin; do echo "$ext => $pin,${NOMBRE[$ext]}"; done < "$DATOS"
} > /etc/asterisk/voicemail.conf

echo "== 5. extensions.conf (plan de marcado)"
cat > /etc/asterisk/extensions.conf <<'EOF'
; ===== FIRULAIS SRL - plan de marcado =====
[general]
static=yes
writeprotect=yes

[internos]
; Llamada entre internos 101-199: suena 20 s y si no atiende va al buzón de voz
exten => _1XX,1,NoOp(Llamada de ${CALLERID(all)} al interno ${EXTEN})
 same => n,Dial(PJSIP/${EXTEN},20)
 same => n,GotoIf($["${DIALSTATUS}" = "BUSY"]?ocupado)
 same => n,VoiceMail(${EXTEN}@firulais,u)
 same => n,Hangup()
 same => n(ocupado),VoiceMail(${EXTEN}@firulais,b)
 same => n,Hangup()

; 600: prueba de eco (se escucha la propia voz -> verifica audio y latencia)
exten => 600,1,Answer()
 same => n,Playback(demo-echotest)
 same => n,Echo()
 same => n,Hangup()

; 700: mensaje de prueba grabado
exten => 700,1,Answer()
 same => n,Playback(hello-world)
 same => n,Hangup()

; *97: escuchar el propio buzón de voz
exten => *97,1,VoiceMailMain(${CALLERID(num)}@firulais)
 same => n,Hangup()
EOF

echo "== 6. rtp.conf, logger.conf y modules.conf"
# app_voicemail_odbc choca con app_voicemail (buzones en archivos) y al fallar se lleva la aplicacion VoiceMail
grep -q "^noload => app_voicemail_odbc.so" /etc/asterisk/modules.conf || \
  sed -i '/^\[modules\]/a noload => app_voicemail_odbc.so\nnoload => app_voicemail_imap.so' /etc/asterisk/modules.conf
cat > /etc/asterisk/rtp.conf <<'EOF'
[general]
rtpstart=10000
rtpend=20000
EOF
cat > /etc/asterisk/logger.conf <<'EOF'
[general]
dateformat=%F %T
[logfiles]
console => notice,warning,error
messages.log => notice,warning,error,security
full.log => notice,warning,error,verbose,dtmf
EOF
chown -R asterisk:asterisk /etc/asterisk
systemctl enable asterisk
systemctl restart asterisk
sleep 5
asterisk -rx "core show version"
asterisk -rx "pjsip show endpoints"
asterisk -rx "dialplan show internos"

echo "== 7. Firewall UFW"
ufw allow OpenSSH
ufw allow from $RED to any port 5060 proto udp comment 'SIP (senalizacion) solo LAN'
ufw allow from $RED to any port 10000:20000 proto udp comment 'RTP (audio) solo LAN'
ufw --force enable
ufw status verbose

echo "== 8. fail2ban (SSH y Asterisk)"
cat > /etc/fail2ban/jail.d/firulais.local <<'EOF'
[DEFAULT]
bantime  = 30m
findtime = 10m
maxretry = 5
ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true
backend = systemd

[asterisk]
enabled  = true
backend  = auto
port     = 5060
protocol = udp
logpath  = /var/log/asterisk/messages.log
EOF
systemctl enable fail2ban
systemctl restart fail2ban
sleep 3
fail2ban-client status

echo "== 9. SSH endurecido"
cat > /etc/ssh/sshd_config.d/10-firulais.conf <<'EOF'
PermitRootLogin no
MaxAuthTries 3
LoginGraceTime 30
AllowUsers firulais
X11Forwarding no
EOF
sshd -t
systemctl restart ssh

shred -u "$DATOS"
echo "== 10. Resumen"
ss -ulnp | grep 5060 || true
systemctl is-active asterisk ssh fail2ban ufw
echo SETUP-VOIP-OK
