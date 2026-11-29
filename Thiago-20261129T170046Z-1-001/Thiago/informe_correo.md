# Servidor de correo SRV-MAIL y agente Hermes (puntos 13 y 18)

Trabajo Final 2026 · FIRULAIS SRL · 26/11/2026. Versión completa con capturas en el informe LaTeX: capítulos «Servidor de correo» y «Agente de inteligencia artificial con Hermes».

## Qué es

Es el servidor de correo de la empresa, con el dominio `@firulais.local`. Lleva **Postfix** para enviar y recibir (SMTP) y **Dovecot** para leer las casillas (IMAP). En la misma máquina corre el **agente de IA Hermes**: tiene su propia casilla, `hermes@firulais.local`, resume los PDF que le mandan y envía el resumen por Discord. Si Discord falla, el resumen le llega por correo al remitente.

| Dato | Valor |
|---|---|
| VM / equipo | SRV-MAIL / `srv-mail.firulais.local` |
| Sistema | CentOS Stream 10, instalación desatendida con kickstart (CD `OEMDRV`) |
| Recursos | 1,5 GB de RAM, 2 CPU, disco de 20 GB (`hostiocache on`) |
| Red | Modo puente, 10.0.0.21/24, gateway 10.0.0.1 |
| Casillas | `ventas`, `soporte`, `hermes` (usuarios sin consola, Maildir) |
| Puertos | 22 SSH, 25 SMTP, 587 submission (TLS + usuario), 993 IMAPS |
| Seguridad | firewalld, fail2ban (sshd, postfix-sasl, dovecot), SELinux enforcing, root solo por consola |

Las claves están en `~/.config/firulais/`, en los archivos `srv-mail-sudo.pass`, `srv-mail-usuarios.pass` y `root-srv-mail.pass`. Los secretos del agente están en la VM: `/etc/hermes-mail.env` y `~hermes/.hermes/.env`, con permisos 600.

## Scripts

Están en `informe-final-latex/scripts/`:
- `ks-srv-mail.cfg`: el kickstart. VirtualBox 7.2 no prepara CentOS 10 por sí solo, así que el kickstart va en un CD con la etiqueta `OEMDRV`.
- `setup-mail.sh`: instala Postfix, Dovecot, el certificado TLS, firewalld, fail2ban y el SSH endurecido.
- `setup-hermes.sh`: instala Hermes con el instalador oficial (como el usuario `hermes`), configura el modelo OpenRouter, crea el entorno de PyMuPDF y el servicio `hermes-mail`.
- `hermes_mail.py`: el agente. Cada 30 s revisa la casilla por IMAPS, extrae el texto de los adjuntos PDF o de texto, llama a `hermes -t file -z` y envía el resumen por Discord, con respaldo por correo. Después contesta con un acuse de recibo y mueve el correo a *Procesados*.

## Pruebas (26/11/2026)

| # | Prueba | Resultado |
|---|---|---|
| 1 | Ping y traceroute al gateway y a Internet | OK |
| 2 | Servicios y puertos (25, 587, 993) | OK |
| 3 | ventas → soporte por el puerto 587 con TLS y usuario | OK, `250 queued` |
| 4 | Lectura de la casilla de soporte por IMAPS | OK |
| 5 | soporte → ventas con s-nail desde el servidor | OK |
| 6 | Envío por 587 sin contraseña | Rechazado (554) |
| 7 | IMAP sin cifrar (143) desde la red | Bloqueado por el firewall |
| 8 | Contraseña equivocada repetida | fail2ban bloqueó la IP |
| 9 | PDF a hermes@ (de punta a punta) | Resumen de 782 caracteres en unos 3 min. Discord dio 401 (token revocado) y el resumen llegó por correo a ventas |

## Problemas y soluciones

- **Postfix no arrancaba (`master.lock: Permission denied`).** El contexto SELinux de `/var/lib/postfix` estaba mal; se arregló con `restorecon -R`.
- **`chpasswd < archivo` no cambiaba las claves.** SELinux no lo deja leer archivos del home. Se resolvió pasando las claves por una tubería con `cat`.
- **El instalador de Hermes no instalaba Node.** Faltaba `libatomic`.
- **El agente ignoraba el PDF.** El correo tenía partes MIME anidadas; se arregló recorriendo las partes con `walk()`.
- **SRV-FTP quedó en solo lectura.** Estaba prendido al mismo tiempo que la instalación de Hermes, sobre el mismo HDD. Se reparó con `fsck.mode=force fsck.repair=yes` desde GRUB. No hay que prender dos VMs con mucha escritura a la vez.

## Pendiente

- **Discord:** generar un token nuevo del bot en el portal de desarrolladores, cargarlo en `/etc/hermes-mail.env` y correr `sudo systemctl restart hermes-mail`. Después, sacar la captura del mensaje directo.
- **Capturas desde Windows:** PuTTY en 10.0.0.21. Opcional: Thunderbird u Outlook con IMAPS 993 y SMTP 587.
