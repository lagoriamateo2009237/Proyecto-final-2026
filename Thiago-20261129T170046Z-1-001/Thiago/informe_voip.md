# Informe: Telefonía IP (SRV-VOIP) con Asterisk

**Trabajo Final 2026 — FIRULAIS SRL** · 5º año Informática · Lic. Hugo Omar Arias
Punto de la consigna: **11** (implementar VoIP con Asterisk, Elastix u otra alternativa).
Fecha: 24 de noviembre de 2026

---

## 1. Objetivo

Dar a FIRULAIS telefonía interna entre oficinas usando la **misma red de datos** (VoIP, voz sobre IP), con una
central **Asterisk** sobre Ubuntu Server: internos por oficina, buzón de voz, prueba de eco y registro de llamadas.

| Concepto | Qué es |
|---|---|
| **SIP** (5060/UDP) | Protocolo que registra los teléfonos en la central y establece y corta las llamadas |
| **RTP** (10000–20000/UDP) | Transporta la voz una vez atendida la llamada |
| **Códec G.711** (ulaw/alaw) | Convierte la voz en datos, sin pérdida de calidad |
| **Softphone** | Programa que hace de teléfono IP en una PC o celular (usamos Linphone) |

```mermaid
flowchart LR
    A["Interno 101<br/>softphone en PC"] -- "SIP 5060/UDP" --> P
    B["Interno 102<br/>softphone en celular"] -- "SIP 5060/UDP" --> P
    subgraph P["SRV-VOIP · 10.0.0.20"]
        AST["Asterisk 22 (PJSIP)<br/>buzón de voz · eco · CDR"]
    end
    A <-. "voz RTP (pasa por la central)" .-> B
```

---

## 2. Servidor

| Parámetro | Valor |
|---|---|
| VM / equipo | SRV-VOIP / `srv-voip` |
| Sistema | Ubuntu Server 26.04.1 LTS |
| RAM / CPU / disco | 1 GB (2 GB al instalar) / 2 / 15 GB |
| Red | Modo puente · **10.0.0.20/24** · gateway 10.0.0.1 · DNS 10.0.0.1 y 8.8.8.8 |
| Software | Asterisk 22.5.2, voces en español, UFW, fail2ban |

### 2.1 Instalación desatendida

En vez de responder el instalador a mano, usamos la **instalación desatendida** de VirtualBox con un archivo
*autoinstall* (idioma, teclado, usuario, IP fija y SSH con clave pública):

```bash
VBoxManage unattended install SRV-VOIP --iso=ubuntu-26.04.1-live-server-amd64.iso \
  --user=firulais --password-file=clave.txt --hostname=srv-voip.firulais.local \
  --locale=es_AR --country=AR --time-zone=America/Argentina/Buenos_Aires \
  --script-template=user-data.tpl
VBoxManage startvm SRV-VOIP --type headless
```

> ⚠️ Al terminar hay que **quitar el disco del instalador** y arrancar desde el disco rígido; si no, la VM se
> reinstala sola (nos pasó).

### 2.2 Asterisk (script `setup-voip.sh`)

```bash
sudo apt install asterisk asterisk-core-sounds-es asterisk-core-sounds-en ufw fail2ban
```

**Internos** (`/etc/asterisk/pjsip.conf`, con plantillas endpoint/aor/auth y claves aleatorias de 16 caracteres):

| Interno | Nombre | Buzón |
|---|---|---|
| 101 | Gerencia | 101@firulais |
| 102 | Administración | 102@firulais |
| 103 | Sistemas | 103@firulais |

Opciones clave del endpoint: `context=internos`, `allow=ulaw,alaw,gsm`, `direct_media=no`,
`rtp_symmetric=yes`, `force_rport=yes`, `rewrite_contact=yes` (teléfonos en Wi-Fi), `language=es`.

**Plan de marcado** (`/etc/asterisk/extensions.conf`):

| Marcar | Resultado |
|---|---|
| 101–199 | Llama al interno 20 s; si no atiende u ocupa, buzón de voz |
| 600 | Prueba de eco (se escucha la propia voz) |
| 700 | Mensaje grabado de prueba |
| *97 | Escuchar el propio buzón |

**Seguridad:** UFW abre 5060/UDP y 10000–20000/UDP **solo para 10.0.0.0/24**; fail2ban con la cárcel `asterisk`;
SSH sin root y solo para `firulais`.

![Red y ping](img-servidores/voip-01-red-y-ping.png)
![Asterisk activo](img-servidores/voip-02-asterisk.png)
![Plan de marcado](img-servidores/voip-03-plan-marcado.png)
![UFW y fail2ban](img-servidores/voip-04-ufw-fail2ban.png)

---

## 3. Pruebas (punto 11.b)

Programa `prueba_sip.py` que hace de **dos softphones** (registro con clave, llamadas SIP y audio RTP con una
"marca" en cada paquete para verificar que llega lo que mandó el otro):

| # | Prueba | Resultado |
|---|---|---|
| 1 | Registro de 101 y 102 | ✅ `200 OK` |
| 2 | 101 → 600 (eco) | ✅ Mensaje en español y luego vuelve nuestro propio audio |
| 3 | 101 → 102 | ✅ Suena, atiende; audio completo en los dos sentidos (119/119 paquetes) |
| 4 | 101 → 103 (sin teléfono) | ✅ Va al buzón; queda `msg0000.wav` en el buzón 103 |
| 5 | Registro con clave incorrecta | ✅ `401 Unauthorized`, contado por fail2ban |

![Llamada en curso](img-servidores/voip-05-llamada-en-curso.png)
![CDR y buzón](img-servidores/voip-06-cdr-y-buzon.png)

### Prueba con softphones reales (para las capturas)

1. Instalar **Linphone** en la PC y en el celular (misma red Wi-Fi).
2. *Usar una cuenta SIP*: usuario `101` (o `102`), contraseña del interno, dominio `10.0.0.20`, transporte **UDP**.
   Las claves están en `~/.config/firulais/srv-voip-internos.pass` (formato: `interno clave pin-del-buzón`).
3. Marcar `600` (eco), llamar del `101` al `102`, dejar un mensaje y escucharlo con `*97`.

---

## 4. Problemas y soluciones

| Problema | Causa | Solución |
|---|---|---|
| La instalación tardaba horas | VirtualBox pasaba cada `fsync` de la VM al disco rígido mecánico del anfitrión (btrfs) | `VBoxManage storagectl SRV-VOIP --name SATA --hostiocache on` (+ `IgnoreFlush`), y `dpkg --configure -a` |
| La VM se reinstaló sola | El disco del instalador seguía conectado y primero en el arranque | Quitarlo y `--boot1 disk` |
| *No application 'VoiceMail'* | `app_voicemail_odbc` fallaba y al descargarse borraba las apps del buzón normal | `noload => app_voicemail_odbc.so` en `modules.conf` |
| `vim` a medio actualizar | Actualización interrumpida | `apt-get update && apt-get --fix-broken install` |

## 5. Comandos útiles

```bash
sudo asterisk -rvvv
sudo asterisk -rx "pjsip show contacts"
sudo asterisk -rx "core show channels"
sudo asterisk -rx "dialplan reload"
sudo tail -f /var/log/asterisk/cdr-csv/Master.csv
sudo fail2ban-client status asterisk
```

## 6. Conclusión

SRV-VOIP quedó funcionando: los internos se registran con claves fuertes, las llamadas entre internos tienen audio en
los dos sentidos, el buzón de voz graba los mensajes y la central solo acepta teléfonos de la red interna.
