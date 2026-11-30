# Mapeo de equipos por piso y oficina (ANSI/TIA-606-B)

Mapeo elaborado a partir del plano AutoCAD `plano de redes - trabajo.dwg`. La identificación usa simbología y esquema de rotulado según ANSI/TIA-606-B. El dibujo gráfico con simbología se realiza sobre el DWG en AutoCAD, Lucidchart o Visio.

## 1. Simbología ANSI/TIA-606-B utilizada

| Símbolo | Equipo | Uso en el mapeo |
|---|---|---|
| WS | Puesto de trabajo / PC | Computadora de escritorio o portátil asignada al puesto |
| PR | Impresora / fotocopiadora / plotter en red | Equipo de impresión con punto de red |
| AP | Punto de acceso inalámbrico | Access Point WiFi por planta |
| SW | Switch | Conmutador de planta o núcleo |
| RACK | Rack / gabinete | Gabinete de comunicaciones o sala de servidores |
| SRV | Servidor | Servidor físico o virtualizado en rack |
| UPS | UPS / SAI | Respaldo de energía para rack/equipos críticos |

## 2. Esquema de identificación

Formato: `PISO-OFICINA-TIPO-NN`. Ejemplo: `1P-CONT-WS-01` identifica la PC 1 de Contaduría en Piso 1.

## Planta Baja

| Oficina / zona | WS | PR | Puntos | Identificación ANSI/TIA-606-B | Notas |
|---|---:|---:|---:|---|---|
| Administración | 4 | 1 | 5 | PB-ADM-WS-01..04; PB-ADM-PR-01 | Mesa de 4 puestos · nivel B |
| Mesa de entrada | 2 | 1 | 3 | PB-MESENT-WS-01..02; PB-MESENT-PR-01 | Atención al público · nivel A |
| Seguridad y entrada 1 | 1 | 0 | 1 | PB-SEGENT1-WS-01 | Nivel A |
| Archivo | 1 | 0 | 1 | PB-ARC-WS-01 | Nivel A |
| Medicina laboral | 2 | 1 | 3 | PB-MEDLAB-WS-01..02; PB-MEDLAB-PR-01 | Datos sensibles de salud · nivel B |
| Despacho | 1 | 1 | 2 | PB-DES-WS-01; PB-DES-PR-01 | Nivel B |
| Asuntos laborales | 6 | 0 | 6 | PB-ASULAB-WS-01..06 | Mesas de 4 y de 2 puestos · nivel B |
| Seguridad y entrada 2 | 1 | 0 | 1 | PB-SEGENT2-WS-01 | Nivel A |
| Nodos de planta (Planta Baja) | 0 | 0 | 0 | PB-SW-01; PB-AP-01; PB-AP-02; PB-RACK-IDF | Infraestructura de red de la planta |

## Piso 1

| Oficina / zona | WS | PR | Puntos | Identificación ANSI/TIA-606-B | Notas |
|---|---:|---:|---:|---|---|
| Salón de reuniones protocolares | 1 | 0 | 1 | 1P-SALREUPR-WS-01 | PC de la mesa de reuniones |
| Seguridad e higiene | 2 | 1 | 3 | 1P-SEGEHIG-WS-01..02; 1P-SEGEHIG-PR-01 | Nivel B |
| Planeamiento | 5 | 1 | 6 | 1P-PLA-WS-01..05; 1P-PLA-PR-01 | Nivel B |
| Recepción | 1 | 0 | 1 | 1P-REC-WS-01 | Nivel A |
| Dirección comercial | 2 | 0 | 2 | 1P-DIRCOM-WS-01..02 | Nivel C |
| Compra y ventas | 3 | 0 | 3 | 1P-COMVEN-WS-01..03 | Nivel B |
| Contaduría | 3 | 0 | 3 | 1P-CON-WS-01..03 | Nivel B |
| Departamento de cargas | 4 | 0 | 4 | 1P-DEPCAR-WS-01..04 | Nivel A |
| Dirección de tesorería | 4 | 1 | 5 | 1P-DIRTES-WS-01..04; 1P-DIRTES-PR-01 | Información financiera · nivel C |
| Nodos de planta (Piso 1) | 0 | 0 | 0 | 1P-SW-01; 1P-AP-01; 1P-AP-02; 1P-RACK-IDF | Infraestructura de red de la planta |

## Piso 2

| Oficina / zona | WS | PR | Puntos | Identificación ANSI/TIA-606-B | Notas |
|---|---:|---:|---:|---|---|
| Director de informática | 1 | 0 | 1 | 2P-DIRINF-WS-01 | Nivel D |
| Dirección informática | 4 | 0 | 4 | 2P-DIRINF-WS-01..04 | Mesa de técnicos · nivel D |
| Prensa y difusión | 2 | 0 | 2 | 2P-PREDIF-WS-01..02 | Edición multimedia · nivel E |
| Envíos a nación | 2 | 1 | 3 | 2P-ENVANAC-WS-01..02; 2P-ENVANAC-PR-01 | Nivel A |
| Redeterminaciones | 2 | 1 | 3 | 2P-RED-WS-01..02; 2P-RED-PR-01 | Nivel B |
| Certificaciones | 2 | 0 | 2 | 2P-CER-WS-01..02 | Nivel B |
| Director de planificación | 1 | 0 | 1 | 2P-DIRPLA-WS-01 | Nivel C |
| Asuntos legales | 4 | 1 | 5 | 2P-ASULEG-WS-01..04; 2P-ASULEG-PR-01 | Nivel B |
| Cocina | 0 | 0 | 0 | 2P-SRV-RACK-MDF / 2P-SRV-01..09 / 2P-UPS-01 | Sala de servidores: rack principal, 9 servidores, UPS, refrigeración |
| Nodos de planta (Piso 2) | 0 | 0 | 0 | 2P-SW-CORE-01; 2P-SW-01; 2P-AP-01; 2P-AP-02; 2P-RACK-MDF | Infraestructura de red de la planta |

## Piso 3

| Oficina / zona | WS | PR | Puntos | Identificación ANSI/TIA-606-B | Notas |
|---|---:|---:|---:|---|---|
| Presidencia | 1 | 0 | 1 | 3P-PRE-WS-01 | Nivel C; cableado blindado (EMI) |
| Secretaría de presidencia | 2 | 1 | 3 | 3P-SECPRE-WS-01..02; 3P-SECPRE-PR-01 | Nivel B |
| Mesa de entrada | 1 | 0 | 1 | 3P-MESENT-WS-01 | Nivel A |
| Dirección de obras | 5 | 1 | 6 | 3P-DIROBR-WS-01..05; 3P-DIROBR-PR-01 | Planos CAD · nivel D |
| Ingeniero jefe | 1 | 1 | 2 | 3P-INGJEF-WS-01; 3P-INGJEF-PR-01 | Planos CAD · nivel D |
| Secretarios | 2 | 0 | 2 | 3P-SEC-WS-01..02 | Nivel B |
| Nodos de planta (Piso 3) | 0 | 0 | 0 | 3P-SW-01; 3P-AP-01; 3P-AP-02; 3P-RACK-IDF | Infraestructura de red de la planta |
