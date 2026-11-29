#!/usr/bin/env python3
"""Agente Hermes de FIRULAIS (SRV-MAIL).

Revisa la casilla hermes@firulais.local por IMAPS. Por cada correo nuevo con adjuntos PDF o de texto:
extrae el contenido, le pide un resumen al agente Hermes (modelo de lenguaje por API REST), envía el
resumen y el archivo por mensaje directo de Discord, le contesta al remitente con un acuse de recibo y
mueve el correo a la carpeta «Procesados».

Configuración por variables de entorno (archivo /etc/hermes-mail.env, permisos 600):
  IMAP_USER, IMAP_PASS        cuenta de correo del agente
  DISCORD_BOT_TOKEN           token del bot de Discord
  DISCORD_USER_ID             usuario de Discord que recibe los resúmenes
"""
import email
import email.policy
import imaplib
import logging
import os
import smtplib
import ssl
import subprocess
import tempfile
import time
from email.message import EmailMessage

import pymupdf  # PyMuPDF (extracción de texto de PDF)
import requests

IMAP_HOST = os.environ.get("IMAP_HOST", "127.0.0.1")
IMAP_USER = os.environ["IMAP_USER"]
IMAP_PASS = os.environ["IMAP_PASS"]
DISCORD_TOKEN = os.environ["DISCORD_BOT_TOKEN"]
DISCORD_USER = os.environ["DISCORD_USER_ID"].split(",")[0].strip()
INTERVALO = int(os.environ.get("INTERVALO", "30"))          # segundos entre revisiones
MAX_BYTES = 10 * 1024 * 1024                                 # tamaño máximo por adjunto
MAX_CHARS = 12000                                            # texto máximo que se le pasa al modelo
EXTENSIONES = (".pdf", ".txt", ".md", ".csv")
API = "https://discord.com/api/v10"

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
log = logging.getLogger("hermes-mail")


def extraer_texto(nombre, datos):
    """Devuelve el texto del adjunto (PDF con PyMuPDF; texto plano decodificado)."""
    if nombre.lower().endswith(".pdf"):
        with pymupdf.open(stream=datos, filetype="pdf") as doc:
            return "\n".join(pagina.get_text() for pagina in doc)
    return datos.decode("utf-8", errors="replace")


def resumir(nombre, texto):
    """Le pide el resumen al agente Hermes en modo de una sola orden (-z)."""
    prompt = (
        "Sos el asistente de la empresa FIRULAIS SRL. Hacé un resumen muy breve en español del siguiente "
        f"documento («{nombre}»): 3 o 4 puntos clave, menos de 1500 caracteres, sin formato Markdown.\n\n"
        + texto[:MAX_CHARS]
    )
    try:
        r = subprocess.run(["hermes", "-t", "file", "-z", prompt],
                           capture_output=True, text=True, timeout=600)
    except subprocess.TimeoutExpired:
        return "Error: Hermes no respondió en 10 minutos."
    if r.returncode == 0 and r.stdout.strip():
        return r.stdout.strip()
    return "Error en Hermes: " + (r.stderr.strip()[-500:] or "sin respuesta")


def enviar_discord(texto, nombre, datos):
    """Abre el canal de mensajes directos con el usuario y le manda el resumen con el archivo."""
    cab = {"Authorization": f"Bot {DISCORD_TOKEN}"}
    canal = requests.post(f"{API}/users/@me/channels", headers=cab,
                          json={"recipient_id": DISCORD_USER}, timeout=30)
    canal.raise_for_status()
    r = requests.post(f"{API}/channels/{canal.json()['id']}/messages", headers=cab,
                      data={"content": texto[:1950]},          # límite de Discord: 2000 caracteres
                      files={"files[0]": (nombre, datos)}, timeout=60)
    r.raise_for_status()


def acuse(remitente, asunto, nombres, respaldo=""):
    """Responde al remitente por el SMTP local (puerto 25, solo desde el propio servidor).
    Si Discord no estuvo disponible, el resumen va en el mismo correo (respaldo)."""
    m = EmailMessage()
    m["From"] = f"Agente Hermes <{IMAP_USER}@firulais.local>"
    m["To"] = remitente
    m["Subject"] = "Recibido: " + (asunto or "(sin asunto)")
    if respaldo:
        cuerpo = ("Recibimos tu correo. Discord no estuvo disponible, así que te mandamos el resumen por acá:\n\n"
                  + respaldo)
    else:
        cuerpo = "Recibimos tu correo. El resumen de " + ", ".join(nombres) + " ya fue enviado por Discord."
    m.set_content(cuerpo + "\n\nFIRULAIS SRL - Agente Hermes")
    with smtplib.SMTP("127.0.0.1", 25) as s:
        s.send_message(m)


def procesar(imap, num):
    _, datos = imap.fetch(num, "(RFC822)")
    msg = email.message_from_bytes(datos[0][1], policy=email.policy.default)
    remitente, asunto = msg.get("From", ""), msg.get("Subject", "")
    log.info("Correo recibido de %s: %s", remitente, asunto)
    hechos, respaldo = [], []
    for parte in msg.walk():               # recorre todas las partes, aunque vengan anidadas
        if parte.is_multipart() or parte.get_content_disposition() != "attachment":
            continue
        tipo = parte.get_content_type()
        # Si el cliente no le puso nombre al adjunto, se deduce la extensión por su tipo MIME
        nombre = parte.get_filename() or {"application/pdf": "adjunto.pdf", "text/plain": "adjunto.txt"}.get(tipo, "adjunto")
        contenido = parte.get_payload(decode=True) or b""
        if not nombre.lower().endswith(EXTENSIONES):
            log.warning("Adjunto ignorado (tipo no permitido): %s", nombre)
            continue
        if len(contenido) > MAX_BYTES:
            log.warning("Adjunto ignorado (más de 10 MB): %s", nombre)
            continue
        texto = extraer_texto(nombre, contenido)
        if not texto.strip():
            log.warning("Adjunto sin texto extraíble: %s", nombre)
            continue
        resumen = resumir(nombre, texto)
        log.info("Resumen de %s generado por Hermes (%d caracteres): %s", nombre, len(resumen),
                 resumen[:300].replace("\n", " "))
        try:
            enviar_discord(f"Resumen de «{nombre}» (de {remitente}):\n{resumen}", nombre, contenido)
            log.info("Resumen de %s enviado por Discord", nombre)
        except requests.RequestException as e:
            log.error("Discord no disponible (%s): el resumen se envía por correo", e)
            respaldo.append(f"«{nombre}»:\n{resumen}")
        hechos.append(nombre)
    if hechos:
        acuse(remitente, asunto, hechos, "\n\n".join(respaldo))
        log.info("Acuse de recibo enviado a %s", remitente)
    imap.copy(num, "Procesados")
    imap.store(num, "+FLAGS", "\\Deleted")


def revisar():
    contexto = ssl.create_default_context()
    contexto.check_hostname = False
    contexto.verify_mode = ssl.CERT_NONE        # certificado autofirmado del propio servidor (localhost)
    with imaplib.IMAP4_SSL(IMAP_HOST, 993, ssl_context=contexto) as imap:
        imap.login(IMAP_USER, IMAP_PASS)
        imap.select("INBOX")
        _, nums = imap.search(None, "UNSEEN")
        for num in nums[0].split():
            try:
                procesar(imap, num)
            except Exception:
                log.exception("Error procesando el correo %s", num.decode())
        imap.expunge()


def main():
    log.info("Agente Hermes iniciado: revisa %s@firulais.local cada %d s", IMAP_USER, INTERVALO)
    while True:
        try:
            revisar()
        except Exception:
            log.exception("Error al revisar la casilla")
        time.sleep(INTERVALO)


if __name__ == "__main__":
    main()
