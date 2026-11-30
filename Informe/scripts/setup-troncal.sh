#!/bin/bash
# FIRULAIS SRL - Trabajo Final 2026 - Punto 11: troncal SIP de SRV-VOIP hacia el proveedor.
# Uso (en SRV-VOIP): sudo bash setup-troncal.sh <IP_del_proveedor> <archivo_con_la_clave>
# Es idempotente: borra el bloque anterior de la troncal (entre las marcas) y lo vuelve a escribir.
set -euo pipefail
PROV="$1"; CLAVE="$(tr -d '\n' < "$2")"
DID=2966400100
INI=';;; >>> troncal-proveedor'; FIN=';;; <<< troncal-proveedor'
quitar() { sed -i "/^$INI/,/^$FIN/d" "$1"; }

echo "== 1. pjsip.conf: registro, autenticación, endpoint e identificación por IP"
quitar /etc/asterisk/pjsip.conf
cat >> /etc/asterisk/pjsip.conf <<CONF
$INI
; La central se registra en el proveedor con su número (DID) para recibir llamadas
[troncal-proveedor]
type=registration
transport=transport-udp
outbound_auth=troncal-proveedor
server_uri=sip:$PROV:5070
client_uri=sip:firulais@$PROV:5070
contact_user=$DID
retry_interval=30
expiration=300

[troncal-proveedor]
type=auth
auth_type=userpass
username=firulais
password=$CLAVE

[troncal-proveedor]
type=aor
contact=sip:$PROV:5070
qualify_frequency=60

[troncal-proveedor]
type=endpoint
transport=transport-udp
context=desde-troncal
disallow=all
allow=ulaw,alaw
outbound_auth=troncal-proveedor
aors=troncal-proveedor
from_user=firulais
direct_media=no
rtp_symmetric=yes
language=es

; Las llamadas que llegan desde la IP y el puerto del proveedor son de la troncal
; (con el puerto, un softphone en la misma PC que el proveedor sigue siendo un interno)
[troncal-proveedor]
type=identify
endpoint=troncal-proveedor
match=$PROV:5070
$FIN
CONF
chmod 640 /etc/asterisk/pjsip.conf; chown asterisk:asterisk /etc/asterisk/pjsip.conf

echo "== 2. extensions.conf: ruta de salida (0 + número) y entrada por el DID"
quitar /etc/asterisk/extensions.conf
sed -i "/^include => salida-troncal/d" /etc/asterisk/extensions.conf
sed -i "/^\[internos\]/a include => salida-troncal" /etc/asterisk/extensions.conf
cat >> /etc/asterisk/extensions.conf <<CONF
$INI
[salida-troncal]
; Llamada externa: 0 + número. Se saca el 0 y sale por la troncal con el número de FIRULAIS.
exten => _0X.,1,NoOp(Llamada externa de \${CALLERID(num)} a \${EXTEN:1})
 same => n,Set(CALLERID(num)=$DID)
 same => n,Dial(PJSIP/\${EXTEN:1}@troncal-proveedor,40)
 same => n,Hangup()

[desde-troncal]
; Llamada entrante al número de FIRULAIS: suena en Gerencia (101); si no atiende, buzón de voz
exten => $DID,1,NoOp(Llamada entrante de \${CALLERID(num)})
 same => n,Dial(PJSIP/101,20)
 same => n,VoiceMail(101@firulais,u)
 same => n,Hangup()
exten => _X.,1,Hangup(1)
$FIN
CONF

echo "== 3. Recargar Asterisk y verificar"
asterisk -rx "core reload" >/dev/null
sleep 5
asterisk -rx "pjsip show registrations"
asterisk -rx "dialplan show salida-troncal"
