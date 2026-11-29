# Simulación en Cisco Packet Tracer – Planta Baja

Trabajo Final 2026 · FIRULAIS SRL · Punto 3 (simulación de un piso) y fase lógica del punto 1 (VLANs por departamento).

- **Archivo de la simulación:** `planta_baja_firulais.pkt`
- **Script que la arma:** `planta_baja.js` (y `agregar_ap.js`, que suma el punto de acceso Wi-Fi a un `.pkt` ya armado)
- **Herramienta:** Cisco Packet Tracer 9.0.1

## 1. Qué se simula

Simulamos la Planta Baja del edificio, con los mismos equipos y bocas que el plano de cableado (`medidas_cableado_planta_baja.md`): 22 bocas, que son 18 computadoras y 4 impresoras/fotocopiadoras. Las bocas llegan a un switch ubicado en la escalera, junto al baño de hombres.

El switch de la planta se conecta por una troncal a un router que representa el núcleo de la red en la sala de servidores de la 2da planta. Ese router da salida a un servidor web (SRV-WEB).

| Equipo | Modelo en Packet Tracer | Función |
|---|---|---|
| R-NUCLEO | Cisco ISR 2911 | Gateway de cada VLAN (router-on-a-stick) y servidor DHCP |
| SW-PB | Cisco Catalyst 2960-24TT | Switch de planta: 22 bocas, 2 puertos de reserva y una troncal |
| SRV-WEB | Server-PT | Servidor web (HTTP) y DNS (`firulais.local`) en la sala de servidores |
| PC-PB-… (18) | PC-PT | Puestos de trabajo; toman IP por DHCP |
| IMP-PB-… (4) | Printer-PT | Impresoras/fotocopiadoras en red, con IP fija |
| AP-PB-01 | AccessPoint-PT | Punto de acceso Wi-Fi en Fa0/23, VLAN 28, SSID `FIRULAIS-PB` (WPA2-PSK) |
| TAB-PB-01 | TabletPC-PT | Cliente inalámbrico de prueba; toma IP por DHCP |

## 2. VLANs y direccionamiento

Usamos una VLAN por departamento, como pide la fase lógica del punto 1. Así el tráfico de cada sector queda separado y solo pasa de una VLAN a otra a través del router.

| VLAN | Nombre | Departamento | Subred | Gateway | Impresora (fija) | Equipos |
|---|---|---|---|---|---|---|
| 21 | ADMINISTRACION | Administración | 192.168.21.0/24 | .1 | .250 | 4 PC + 1 impresora |
| 22 | MESA_ENTRADA | Mesa de Entrada | 192.168.22.0/24 | .1 | .250 | 2 PC + 1 impresora |
| 23 | SEGURIDAD | Seguridad y Entrada (izq. y der.) | 192.168.23.0/24 | .1 | – | 2 PC |
| 24 | ARCHIVO | Archivo | 192.168.24.0/24 | .1 | – | 1 PC |
| 25 | MEDICINA_LABORAL | Medicina Laboral | 192.168.25.0/24 | .1 | .250 | 2 PC + 1 impresora |
| 26 | DESPACHO | Despacho | 192.168.26.0/24 | .1 | .250 | 1 PC + 1 impresora |
| 27 | ASUNTOS_LABORALES | Asuntos Laborales | 192.168.27.0/24 | .1 | – | 6 PC |
| 28 | WIFI | Wi-Fi de la planta | 192.168.28.0/24 | .1 | – | AP-PB-01 + clientes inalámbricos |
| 99 | GESTION | Administración del switch | 192.168.99.0/24 | .1 | – | SW-PB = 192.168.99.2 |
| – | (sin VLAN) | Sala de servidores | 192.168.10.0/24 | .1 | – | SRV-WEB = 192.168.10.10 |

**DHCP (en R-NUCLEO):** cada VLAN tiene su pool. Excluimos de la entrega automática las direcciones `.1` a `.9` (gateway y equipos de red) y `.250` a `.254` (impresoras). Cada PC recibe su IP, la máscara, el gateway `.1` de su VLAN y el DNS 192.168.10.10.

> **Nota para el informe:** en el sistema web (inventario) usamos una subred por planta (192.168.20.0/24 para la Planta Baja). En esta simulación aplicamos la segmentación por departamento que pide la consigna, por eso las direcciones no coinciden con las del inventario.

## 3. Puertos del switch SW-PB

| Puerto | Boca del plano | Equipo | VLAN |
|---|---|---|---|
| Fa0/1 – Fa0/4 | 1 · Administración, mesa de 4 puestos | PC-PB-ADM-01 a 04 | 21 |
| Fa0/5 | 2 · Administración, impresora | IMP-PB-ADM-01 | 21 |
| Fa0/6 | 3 · Mesa de Entrada, impresora | IMP-PB-MES-01 | 22 |
| Fa0/7 | 4 · Mesa de Entrada, escritorio izq. | PC-PB-MES-01 | 22 |
| Fa0/8 | 5 · Mesa de Entrada, escritorio der. | PC-PB-MES-02 | 22 |
| Fa0/9 | 6 · Seguridad y Entrada (izq.) | PC-PB-SEG-01 | 23 |
| Fa0/10 | 7 · Archivo | PC-PB-ARC-01 | 24 |
| Fa0/11 | 8 · Medicina Laboral, escritorio der. | PC-PB-MED-01 | 25 |
| Fa0/12 | 9 · Medicina Laboral, escritorio izq. | PC-PB-MED-02 | 25 |
| Fa0/13 | 10 · Medicina Laboral, impresora | IMP-PB-MED-01 | 25 |
| Fa0/14 | 11 · Despacho, impresora | IMP-PB-DES-01 | 26 |
| Fa0/15 | 12 · Despacho, escritorio | PC-PB-DES-01 | 26 |
| Fa0/16 – Fa0/19 | 13 · Asuntos Laborales, mesa de 4 puestos | PC-PB-ASU-01 a 04 | 27 |
| Fa0/20 – Fa0/21 | 14 · Asuntos Laborales, mesa de 2 puestos | PC-PB-ASU-05 y 06 | 27 |
| Fa0/22 | 15 · Seguridad y Entrada (der.) | PC-PB-SED-01 | 23 |
| Fa0/23 | – | AP-PB-01 (Wi-Fi) | 28 |
| Fa0/24 | – | Reserva (apagado) | – |
| Gi0/1 | – | Troncal 802.1Q a R-NUCLEO Gi0/0 (VLANs 21-28 y 99) | trunk |

Los puertos de acceso tienen `spanning-tree portfast` para que las PCs tengan red apenas se conectan. Cada puerto tiene una descripción con su número de boca, así se encuentra fácil en el rack.

## 4. Configuración principal

**R-NUCLEO (extracto, se repite para cada VLAN):**
```
hostname R-NUCLEO
interface GigabitEthernet0/0
 no shutdown
interface GigabitEthernet0/0.21
 description ADMINISTRACION
 encapsulation dot1Q 21
 ip address 192.168.21.1 255.255.255.0
interface GigabitEthernet0/1
 ip address 192.168.10.1 255.255.255.0
 no shutdown
ip dhcp excluded-address 192.168.21.1 192.168.21.9
ip dhcp excluded-address 192.168.21.250 192.168.21.254
ip dhcp pool VLAN21-ADMINISTRACION
 network 192.168.21.0 255.255.255.0
 default-router 192.168.21.1
 dns-server 192.168.10.10
```

**SW-PB (extracto):**
```
hostname SW-PB
vlan 21
 name ADMINISTRACION
interface FastEthernet0/1
 description Boca 1 Administración mesa 4 - PC-PB-ADM-01
 switchport mode access
 switchport access vlan 21
 spanning-tree portfast
interface GigabitEthernet0/1
 switchport mode trunk
 switchport trunk allowed vlan 21-28,99
interface Vlan99
 ip address 192.168.99.2 255.255.255.0
ip default-gateway 192.168.99.1
```

**SRV-WEB:** IP 192.168.10.10/24, gateway 192.168.10.1. Tiene el servicio HTTP con una página de FIRULAIS y el servicio DNS con los registros `firulais.local` y `srv-web.firulais.local` → 192.168.10.10.

La configuración completa se puede ver en Packet Tracer con `show running-config` en cada equipo.

## 5. Cómo se armó

La topología no se dibujó a mano: la arma el script `planta_baja.js`, que usa la API de scripting de Packet Tracer (File Script Module). El script crea los dispositivos, los cables y las notas, carga la configuración IOS del router y del switch, y configura las PCs, las impresoras y el servidor. Así la simulación coincide exactamente con el plano de cableado y se puede rehacer en cualquier momento.

Pasos para volver a generarla:
1. Abrir Packet Tracer y crear un archivo nuevo.
2. Ir a **Extensions → Scripting → Edit File Script Module…**
3. En la pestaña **General**, en *Security Privileges*, marcar todos los privilegios.
4. En la pestaña **Script Engine**, seleccionar `main.js`, borrar su contenido y pegar el contenido de `planta_baja.js`.
5. Presionar **Run File**. La red aparece armada. A los ~25 segundos aparece una nota con el autochequeo del DHCP.
6. En Packet Tracer 9 el script deja las PCs sin IP (0.0.0.0) aunque les pide DHCP. Por eso, en cada PC hay que entrar a **Desktop → IP Configuration** y marcar **DHCP**: toma enseguida la IP de su VLAN (por ejemplo, PC-PB-ADM-01 recibe 192.168.21.10).
7. Volver a **Script Engine**, borrar el código de `main.js` (así el `.pkt` no pide permisos de script al abrirse) y cerrar la ventana.
8. **File → Save As…** `planta_baja_firulais.pkt`.

### Agregar el punto de acceso a un `.pkt` ya armado
1. Abrir el `.pkt` (por ejemplo `Planta baja conexiones .pkt`).
2. **Extensions → Scripting → Edit File Script Module…**, marcar los privilegios en **General**, y en **Script Engine** pegar `agregar_ap.js` en `main.js`.
3. **Run File**: crea la VLAN 28 (subinterfaz Gi0/0.28 y su DHCP en R-NUCLEO; VLAN, puerto Fa0/23 y troncal 21-28,99 en SW-PB), el AP-PB-01 con su cable a Fa0/23 y la tablet TAB-PB-01.
4. Si la nota del script dice «Falta configurar a mano»: en **AP-PB-01 → Config → Port 1** poner SSID `FIRULAIS-PB`, *WPA2-PSK* y la clave `Firulais2026`; en **TAB-PB-01 → Config → Wireless0** los mismos datos, y en **Desktop → IP Configuration** marcar **DHCP**.
5. Borrar el código de `main.js` y guardar.

## 6. Pruebas de funcionamiento

| # | Prueba | Dónde | Resultado esperado |
|---|---|---|---|
| 1 | `ipconfig` | PC-PB-ADM-01 → Desktop → Command Prompt | IP 192.168.21.x, gateway 192.168.21.1, DNS 192.168.10.10 |
| 2 | `ping 192.168.21.1` | PC-PB-ADM-01 | Responde (llega a su gateway) |
| 3 | `ping 192.168.21.250` | PC-PB-ADM-01 | Responde (impresora de su misma VLAN) |
| 4 | `ping` a una PC de Asuntos Laborales (192.168.27.x) | PC-PB-ADM-01 | Responde a través del router (ruteo entre VLANs) |
| 5 | `ping 192.168.10.10` | Cualquier PC | Responde (llega a la sala de servidores) |
| 6 | Navegador → `http://firulais.local` | Cualquier PC → Desktop → Web Browser | Se ve la página de FIRULAIS (DNS y HTTP funcionan) |
| 7 | `show vlan brief` | SW-PB → CLI | VLANs 21-27 y 99 con sus puertos asignados |
| 8 | `show interfaces trunk` | SW-PB → CLI | Gi0/1 en modo trunk con las VLANs 21-27 y 99 |
| 9 | `show ip dhcp binding` | R-NUCLEO → CLI | Las 18 PCs con su IP asignada |
| 10 | `show ip interface brief` | R-NUCLEO → CLI | Subinterfaces Gi0/0.21 a .28 y .99, y Gi0/1, *up/up* |
| 11 | `ipconfig` | TAB-PB-01 → Desktop → Command Prompt | IP 192.168.28.x por Wi-Fi, gateway 192.168.28.1 |
| 12 | `ping 192.168.10.10` y navegador → `http://firulais.local` | TAB-PB-01 | Llega al servidor por Wi-Fi |

Para el informe conviene sacar una captura de cada prueba y una de la topología completa.
