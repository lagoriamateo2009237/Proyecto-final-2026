"""Prueba automática de la central Asterisk: dos softphones SIP simulados (UDP, digest MD5, RTP PCMU).

Uso: python3 -I prueba_sip.py <ip_pc> <ip_central> <archivo_internos>
El archivo de internos tiene líneas "interno clave pin". Las claves no se imprimen.
"""
import hashlib
import os
import random
import re
import socket
import struct
import sys
import threading
import time

IP_PC, PBX = None, None      # los define configurar() (o el bloque principal)
CLAVES = {}


def configurar(ip_pc, pbx, archivo_internos):
    global IP_PC, PBX
    IP_PC, PBX = ip_pc, pbx
    for linea in open(archivo_internos):
        partes = linea.split()
        if len(partes) >= 2:
            CLAVES[partes[0]] = partes[1]


def md5(s):
    return hashlib.md5(s.encode()).hexdigest()


def rnd(n=10):
    return ''.join(random.choice('abcdef0123456789') for _ in range(n))


def log(msg):
    print(time.strftime('%H:%M:%S'), msg, flush=True)


class Telefono:
    def __init__(self, interno, puerto_sip, puerto_rtp):
        self.ext = interno
        self.clave = CLAVES[interno]
        self.sip = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.sip.bind((IP_PC, puerto_sip))
        self.sip.settimeout(0.5)
        self.psip = puerto_sip
        self.rtp = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.rtp.bind((IP_PC, puerto_rtp))
        self.rtp.settimeout(0.05)
        self.prtp = puerto_rtp
        self.tag = rnd()
        self.cseq = 1
        self.cola = []
        self.vivo = True
        self.llamada_entrante = None
        self.recibidos = []
        threading.Thread(target=self._escuchar, daemon=True).start()

    # ---------- transporte ----------
    def enviar(self, texto):
        # Cabeceras con \n -> \r\n; el cuerpo (SDP) ya viene en \r\n y no se toca.
        cab, _, cuerpo = texto.partition('\n\n')
        self.sip.sendto((cab.replace('\n', '\r\n') + '\r\n\r\n' + cuerpo).encode(), (PBX, 5060))

    def _escuchar(self):
        while self.vivo:
            try:
                datos, _ = self.sip.recvfrom(65535)
            except socket.timeout:
                continue
            msg = datos.decode(errors='replace')
            primera = msg.split('\r\n', 1)[0]
            if primera.startswith('SIP/2.0'):
                self.cola.append(msg)
            else:
                self._pedido(msg, primera)

    def esperar(self, metodo, codigos, seg=15):
        fin = time.time() + seg
        while time.time() < fin:
            for m in list(self.cola):
                cod = int(m.split()[1])
                if re.search(r'^CSeq:\s*\d+\s+%s' % metodo, m, re.M | re.I) and cod in codigos:
                    self.cola.remove(m)
                    return m
                if cod < 200 or cod in (401, 407) and 401 not in codigos:
                    pass
            time.sleep(0.05)
        return None

    @staticmethod
    def cab(msg, nombre):
        m = re.search(r'^%s:\s*(.*)$' % nombre, msg, re.M | re.I)
        return m.group(1).strip() if m else ''

    def respuesta(self, pedido, codigo, texto, sdp=''):
        lineas = [f'SIP/2.0 {codigo} {texto}']
        for h in ('Via', 'From', 'Call-ID', 'CSeq'):
            for v in re.findall(r'^%s:\s*(.*)$' % h, pedido, re.M | re.I):
                lineas.append(f'{h}: {v.strip()}')
        to = self.cab(pedido, 'To')
        if ';tag=' not in to:
            to += f';tag={self.tag}'
        lineas.append(f'To: {to}')
        lineas.append(f'Contact: <sip:{self.ext}@{IP_PC}:{self.psip}>')
        if sdp:
            lineas.append('Content-Type: application/sdp')
        lineas.append(f'Content-Length: {len(sdp)}')
        self.enviar('\n'.join(lineas) + '\n\n' + sdp)

    def _pedido(self, msg, primera):
        metodo = primera.split()[0]
        if metodo == 'OPTIONS':
            self.respuesta(msg, 200, 'OK')
        elif metodo == 'INVITE':
            self.respuesta(msg, 100, 'Trying')
            self.respuesta(msg, 180, 'Ringing')
            time.sleep(1)
            self.respuesta(msg, 200, 'OK', self.sdp())
            cuerpo = msg.split('\r\n\r\n', 1)[1]
            self.llamada_entrante = {'pedido': msg, 'rtp': self.rtp_remoto(cuerpo)}
            log(f'[{self.ext}] llamada entrante de {self.cab(msg, "From").split(";")[0]} -> atendida (200 OK)')
        elif metodo == 'BYE':
            self.respuesta(msg, 200, 'OK')
            log(f'[{self.ext}] la otra parte cortó (BYE) -> 200 OK')
            self.llamada_entrante = None
        elif metodo == 'ACK':
            pass
        else:
            self.respuesta(msg, 200, 'OK')

    # ---------- SIP ----------
    def autorizacion(self, desafio, metodo, uri):
        realm = re.search(r'realm="([^"]+)"', desafio).group(1)
        nonce = re.search(r'nonce="([^"]+)"', desafio).group(1)
        ha1 = md5(f'{self.ext}:{realm}:{self.clave}')
        ha2 = md5(f'{metodo}:{uri}')
        if 'qop=' in desafio:
            cnonce, nc = rnd(8), '00000001'
            resp = md5(f'{ha1}:{nonce}:{nc}:{cnonce}:auth:{ha2}')
            return (f'Digest username="{self.ext}", realm="{realm}", nonce="{nonce}", uri="{uri}", '
                    f'response="{resp}", algorithm=MD5, qop=auth, nc={nc}, cnonce="{cnonce}"')
        resp = md5(f'{ha1}:{nonce}:{ha2}')
        return (f'Digest username="{self.ext}", realm="{realm}", nonce="{nonce}", uri="{uri}", '
                f'response="{resp}", algorithm=MD5')

    def base(self, metodo, uri, to, callid, extra=(), cuerpo=''):
        b = f'z9hG4bK{rnd()}'
        lineas = [f'{metodo} {uri} SIP/2.0', f'Via: SIP/2.0/UDP {IP_PC}:{self.psip};branch={b};rport',
                  'Max-Forwards: 70', f'From: <sip:{self.ext}@{PBX}>;tag={self.tag}', f'To: {to}',
                  f'Call-ID: {callid}', f'CSeq: {self.cseq} {metodo}',
                  f'Contact: <sip:{self.ext}@{IP_PC}:{self.psip}>', 'User-Agent: FIRULAIS-prueba-SIP']
        lineas += list(extra)
        if cuerpo:
            lineas.append('Content-Type: application/sdp')
        lineas.append(f'Content-Length: {len(cuerpo)}')
        return '\n'.join(lineas) + '\n\n' + cuerpo, b

    def registrar(self):
        uri, callid = f'sip:{PBX}', rnd(16)
        to = f'<sip:{self.ext}@{PBX}>'
        msg, _ = self.base('REGISTER', uri, to, callid, ['Expires: 300'])
        self.enviar(msg)
        r = self.esperar('REGISTER', (401, 200))
        if r and r.split()[1] == '401':
            self.cseq += 1
            auth = self.autorizacion(self.cab(r, 'WWW-Authenticate'), 'REGISTER', uri)
            msg, _ = self.base('REGISTER', uri, to, callid, ['Expires: 300', f'Authorization: {auth}'])
            self.enviar(msg)
            r = self.esperar('REGISTER', (200, 401, 403))
        self.cseq += 1
        ok = bool(r) and r.split()[1] == '200'
        log(f'[{self.ext}] REGISTER -> {r.split(chr(13))[0] if r else "sin respuesta"}')
        return ok

    def sdp(self):
        return (f'v=0\no=- {random.randint(100000, 999999)} 1 IN IP4 {IP_PC}\ns=prueba\nc=IN IP4 {IP_PC}\nt=0 0\n'
                f'm=audio {self.prtp} RTP/AVP 0\na=rtpmap:0 PCMU/8000\na=sendrecv\n').replace('\n', '\r\n')

    @staticmethod
    def rtp_remoto(cuerpo):
        ip = re.search(r'c=IN IP4 (\S+)', cuerpo).group(1)
        puerto = int(re.search(r'm=audio (\d+)', cuerpo).group(1))
        return (ip, puerto)

    def llamar(self, destino):
        uri, callid = f'sip:{destino}@{PBX}', rnd(16)
        to = f'<sip:{destino}@{PBX}>'
        sdp = self.sdp()
        msg, branch = self.base('INVITE', uri, to, callid, (), sdp)
        self.enviar(msg)
        r = self.esperar('INVITE', (401, 407, 200, 486, 404, 603), 20)
        if r and r.split()[1] in ('401', '407'):
            ack = (f'ACK {uri} SIP/2.0\nVia: SIP/2.0/UDP {IP_PC}:{self.psip};branch={branch};rport\n'
                   f'Max-Forwards: 70\nFrom: <sip:{self.ext}@{PBX}>;tag={self.tag}\nTo: {self.cab(r, "To")}\n'
                   f'Call-ID: {callid}\nCSeq: {self.cseq} ACK\nContent-Length: 0\n\n')
            self.enviar(ack)
            self.cseq += 1
            auth = self.autorizacion(self.cab(r, 'WWW-Authenticate') or self.cab(r, 'Proxy-Authenticate'),
                                     'INVITE', uri)
            msg, branch = self.base('INVITE', uri, to, callid, [f'Authorization: {auth}'], sdp)
            self.enviar(msg)
            r = self.esperar('INVITE', (200, 486, 404, 603, 480), 30)
        if not r or r.split()[1] != '200':
            log(f'[{self.ext}] INVITE a {destino} -> {r.split(chr(13))[0] if r else "sin respuesta"}')
            return None
        to_tag = self.cab(r, 'To')
        contacto = re.search(r'<([^>]+)>', self.cab(r, 'Contact')).group(1)
        ack, _ = self.base('ACK', contacto, to_tag, callid)
        self.enviar(ack)
        log(f'[{self.ext}] INVITE a {destino} -> 200 OK (atendió) y ACK')
        dialogo = {'callid': callid, 'to': to_tag, 'uri': contacto,
                   'rtp': self.rtp_remoto(r.split('\r\n\r\n', 1)[1]), 'cseq': self.cseq}
        self.cseq += 1
        return dialogo

    def cortar(self, d):
        msg, _ = self.base('BYE', d['uri'], d['to'], d['callid'])
        self.enviar(msg)
        r = self.esperar('BYE', (200, 481), 10)
        self.cseq += 1
        log(f'[{self.ext}] BYE -> {r.split(chr(13))[0] if r else "sin respuesta"}')

    # ---------- audio ----------
    def audio(self, remoto, segundos, marca):
        """Envía RTP PCMU (paquetes de 20 ms con una marca reconocible) y junta lo que llega."""
        ssrc, seq, ts = random.getrandbits(32), random.getrandbits(16), random.getrandbits(32)
        recibidos = []
        fin = time.time() + segundos
        while time.time() < fin:
            carga = (marca * 160)[:160]
            pkt = struct.pack('!BBHII', 0x80, 0, seq & 0xFFFF, ts & 0xFFFFFFFF, ssrc) + carga
            self.rtp.sendto(pkt, remoto)
            seq, ts = seq + 1, ts + 160
            t0 = time.time()
            while time.time() - t0 < 0.02:
                try:
                    datos, _ = self.rtp.recvfrom(2048)
                    recibidos.append(datos[12:])
                except socket.timeout:
                    pass
        return recibidos


def resumen(nombre, enviados_marca, recibidos, marca_esperada):
    iguales = sum(1 for c in recibidos if marca_esperada in c)
    log(f'    {nombre}: {len(recibidos)} paquetes de audio recibidos, {iguales} con la marca esperada')
    return iguales


if __name__ == '__main__':
    configurar(sys.argv[1], sys.argv[2], sys.argv[3])
    t101 = Telefono('101', 5061, 40000)
    t102 = Telefono('102', 5062, 40002)
    log('== Prueba 1: registro de los internos')
    ok1, ok2 = t101.registrar(), t102.registrar()

    log('== Prueba 2: 101 llama al 600 (eco)')
    d = t101.llamar('600')
    if d:
        rec = t101.audio(d['rtp'], 35, b'\x11\x22\x33\x44')
        eco = resumen('eco', None, rec, b'\x11\x22\x33\x44' * 4)
        t101.cortar(d)
        log(f'    RESULTADO ECO: {"OK, la central devolvió nuestra propia voz" if eco else "sin eco"}')

    time.sleep(2)
    log('== Prueba 3: 101 llama al 102 (audio en los dos sentidos)')
    d = t101.llamar('102')
    if d:
        for _ in range(40):
            if t102.llamada_entrante:
                break
            time.sleep(0.1)
        rec102 = []
        hilo = threading.Thread(target=lambda: rec102.extend(
            t102.audio(t102.llamada_entrante['rtp'], 6, b'\xA1\xB2\xC3\xD4')))
        hilo.start()
        rec101 = t101.audio(d['rtp'], 6, b'\x55\x66\x77\x88')
        hilo.join()
        a = resumen('101 escucha a 102', None, rec101, b'\xA1\xB2\xC3\xD4' * 4)
        b = resumen('102 escucha a 101', None, rec102, b'\x55\x66\x77\x88' * 4)
        t101.cortar(d)
        log(f'    RESULTADO LLAMADA 101-102: {"OK, audio en los dos sentidos" if a and b else "falta audio"}')

    time.sleep(2)
    log('== Prueba 4: 101 llama al 103 (no registrado) -> buzón de voz')
    d = t101.llamar('103')
    if d:
        # Señal fuerte en u-law (0x7F/0xFF son silencio y el buzón descarta los mensajes mudos)
        t101.audio(d['rtp'], 20, b'\x10\x90\x05\x85\x20\xa0')
        t101.cortar(d)

    time.sleep(2)
    log('== Prueba 5: registro con clave incorrecta (debe rechazar)')
    malo = Telefono('103', 5063, 40004)
    malo.clave = 'clave-incorrecta'
    log(f'    RESULTADO CLAVE INCORRECTA: {"rechazado (correcto)" if not malo.registrar() else "ACEPTADO (mal)"}')
    for t in (t101, t102, malo):
        t.vivo = False
