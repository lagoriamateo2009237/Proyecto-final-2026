"""Prueba de la troncal SIP: el interno 101 (softphone simulado) llama hacia afuera por la troncal
y recibe una llamada que entra desde el proveedor al número de FIRULAIS.

Uso: python3 -I prueba_troncal.py <ip_pc> <ip_central> <archivo_internos>
La llamada entrante la dispara el proveedor (ver la sección «Troncal SIP» del informe).
"""
import os
import subprocess
import sys
import threading
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prueba_sip as sip  # noqa: E402

sip.configurar(sys.argv[1], sys.argv[2], sys.argv[3])
t101 = sip.Telefono('101', 5061, 40000)
sip.log('== Prueba T1: registro del interno 101')
t101.registrar()

sip.log('== Prueba T2: 101 marca 0 + 5551000 (número de prueba del proveedor, devuelve el audio)')
d = t101.llamar('05551000')
salida = False
if d:
    rec = t101.audio(d['rtp'], 8, b'\x21\x43\x65\x87')
    salida = sip.resumen('eco a través de la troncal', None, rec, b'\x21\x43\x65\x87' * 4) > 0
    t101.cortar(d)
sip.log(f'    RESULTADO SALIENTE: {"OK, la llamada salió por la troncal y volvió el audio" if salida else "FALLA"}')

time.sleep(2)
sip.log('== Prueba T3: el proveedor llama al número de FIRULAIS (2966400100) -> suena el 101')
subprocess.run(['podman', 'exec', 'proveedor-sim', 'asterisk', '-rx',
                'channel originate Local/2966400100@hacia-firulais application Echo'], check=False)
for _ in range(100):
    if t101.llamada_entrante:
        break
    time.sleep(0.1)
entrada = False
if t101.llamada_entrante:
    rec = t101.audio(t101.llamada_entrante['rtp'], 6, b'\x12\x34\x56\x78')
    entrada = sip.resumen('eco desde el proveedor', None, rec, b'\x12\x34\x56\x78' * 4) > 0
    subprocess.run(['podman', 'exec', 'proveedor-sim', 'asterisk', '-rx', 'channel request hangup all'], check=False)
    time.sleep(2)
sip.log(f'    RESULTADO ENTRANTE: {"OK, la llamada entró por la troncal y la atendió el 101" if entrada else "FALLA"}')
t101.vivo = False
sys.exit(0 if salida and entrada else 1)
