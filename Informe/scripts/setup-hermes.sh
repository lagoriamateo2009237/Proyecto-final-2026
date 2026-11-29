#!/bin/bash
# SRV-MAIL (FIRULAIS) - agente de IA Hermes dentro del servidor de correo.
# Uso: sudo bash setup-hermes.sh
#   Necesita en /home/firulais: hermes_mail.py y .hermes-secretos (variables OPENROUTER_KEY, DISCORD_BOT_TOKEN,
#   DISCORD_USER_ID e IMAP_PASS). El archivo de secretos se borra al terminar.
set -euo pipefail
exec > >(tee /home/firulais/setup-hermes.log) 2>&1
SECRETOS=/home/firulais/.hermes-secretos
H=/home/hermes

echo "== 1. Paquetes para compilar dependencias de Python"
dnf -y install gcc python3-devel git curl libatomic

echo "== 2. Instalación de Hermes (instalador oficial) para el usuario hermes"
sudo -u hermes -H bash -c 'curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash -s -- --non-interactive --skip-browser --skip-computer-use'
HERMES_BIN=$(sudo -u hermes -H bash -c 'command -v hermes || ls ~/.local/bin/hermes' )
echo "Hermes: $HERMES_BIN"

echo "== 3. Configuración del modelo (OpenRouter por API REST) y secretos"
. "$SECRETOS"
install -d -m 700 -o hermes -g hermes $H/.hermes
cat > $H/.hermes/config.yaml <<'EOF'
model:
  default: "openrouter/free"
  provider: "custom"
  api_key: "${HERMES_CUSTOM_OPENROUTER_AI_API_KEY}"
  base_url: "https://openrouter.ai/api/v1"
EOF
umask 077
printf 'HERMES_CUSTOM_OPENROUTER_AI_API_KEY=%s\nOPENROUTER_API_KEY=%s\n' "$OPENROUTER_KEY" "$OPENROUTER_KEY" > $H/.hermes/.env
printf 'IMAP_USER=hermes\nIMAP_PASS=%s\nDISCORD_BOT_TOKEN=%s\nDISCORD_USER_ID=%s\nPATH=%s/.local/bin:/usr/local/bin:/usr/bin\n' \
  "$IMAP_PASS" "$DISCORD_BOT_TOKEN" "$DISCORD_USER_ID" "$H" > /etc/hermes-mail.env
chown hermes:hermes $H/.hermes/config.yaml $H/.hermes/.env /etc/hermes-mail.env
chmod 600 $H/.hermes/config.yaml $H/.hermes/.env /etc/hermes-mail.env
shred -u "$SECRETOS"
umask 022

echo "== 4. Programa del agente y su entorno virtual (PyMuPDF + requests)"
install -d -m 755 /opt/hermes-mail
install -m 755 /home/firulais/hermes_mail.py /opt/hermes-mail/hermes_mail.py
python3 -m venv /opt/hermes-mail/venv
/opt/hermes-mail/venv/bin/pip install --quiet --upgrade pip
/opt/hermes-mail/venv/bin/pip install --quiet pymupdf requests

echo "== 5. Servicio systemd (arranca solo y se reinicia ante fallas)"
cat > /etc/systemd/system/hermes-mail.service <<'EOF'
[Unit]
Description=Agente Hermes FIRULAIS: resume adjuntos de correo y los envia por Discord
After=network-online.target dovecot.service postfix.service
Wants=network-online.target

[Service]
User=hermes
Group=hermes
WorkingDirectory=/home/hermes
EnvironmentFile=/etc/hermes-mail.env
ExecStart=/opt/hermes-mail/venv/bin/python /opt/hermes-mail/hermes_mail.py
Restart=on-failure
RestartSec=10
NoNewPrivileges=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now hermes-mail
sleep 3
systemctl is-active hermes-mail
journalctl -u hermes-mail -n 5 --no-pager
echo "== Listo"
