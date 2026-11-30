# Checklist – Trabajo Final FIRULAIS SRL

Nov 2, 2026 · @mateo · actualizado **26/11/2026** con lo hecho hasta el 24/11 · **29/11 (noche, Thiago):** troncal VoIP, panel y clave de pfSense, root de SRV-WEB, correo tildado e informe compilando sin errores (rama `thiago/cierre`)

## Resumen

El trabajo final se entrega en **PDF** entre el **13/12 y el 20/12/2026**, y cada punto exige documentar con capturas de pantalla, así que conviene sacarlas mientras hacés cada tarea.

- Tildá cada casilla a medida que avanzás.
- Los servidores (fases 6 a 14) son lo que más tiempo lleva: conviene arrancarlos pronto.
- Andá armando el documento final mientras trabajás, en lugar de dejarlo todo para el final.

> **Estado al 29/11 (noche).** Hechos: red y presupuesto firmado (fase 2), planificación en OpenProject con Anexo A en PDF/A (fase 1 ✅), Packet Tracer (3), mantenimiento/backups/aplicaciones de Camila (4, 5 y 6), AD y clúster (6 y 7 ✅), BD, **Packet Tracer con AP y capturas (3 ✅)**, **VoIP con troncal (9 ✅)**, **firewall con clave del admin cambiada (10 ✅)**, **correo (11 ✅)**, Samba (12 ✅), web y FTP con root por consola (13 y 14), sistema web (15), Hermes (16) e informe LaTeX con los 20 puntos que **compila sin errores** (174+ páginas, con podman + texlive). Falta: contrato/actas/SMART (0, Camila), clúster de BD y balanceador (Mateo; después se conecta la app a la VIP), revisión final. **30/11:** capturas desde Windows hechas (PuTTY en los 5 servidores, FileZilla, Linphone y XAMPP): el informe ya no tiene recuadros naranjas.

## Fase 0: Organización del equipo y herramientas — terminada ✅ (30/11, Camila)

- [x] Definir si trabajás **individual** o en **grupo (3 o 4 integrantes)** → grupal: el informe está en plural y la portada tiene 4 integrantes
- [x] Si es grupal: repartir roles según habilidades (matriz de habilidades) y elegir un **Director de Proyecto** → **Matriz_Habilidades_y_Director_Proyecto.md** de Camila (29/11): Director = Lagoria Mateo; roles por habilidad con responsabilidades
- [x] Si es grupal: redactar el **contrato entre integrantes** → hecho por Camila (30/11) — subir el archivo a `Documentacion/fase 0 (Camila)/`
- [x] Crear el **repositorio centralizado** (GitHub o Google Drive) con permisos de edición grupal → repo de GitHub `nievesthiago24108/firulais-gestion-it` usado como repositorio central del grupo (29/11): ahí se subió la base de credenciales del equipo
- [x] Configurar un **gestor de contraseñas compartido** → KeePassXC (gratis y libre) con base cifrada `Credenciales/firulais-credenciales.kdbx` (21 entradas: VMs, servicios y herramientas); **subida al repo de GitHub del grupo** (29/11) — pendiente: cada uno cambia la clave maestra temporal al abrirla y carga las contraseñas reales
- [x] Acordar que la documentación se actualiza **todos los días** → acuerdo del grupo (bitácora diaria + Discord) (30/11)
- [x] Definir reuniones semanales y llevar **actas** → hechas por Camila (30/11) — subir el archivo
- [x] Definir los objetivos con método **SMART** → definidos por Camila (30/11), alineados con el Anexo A (mejor caso 11/11, peor caso 15/12)
- [x] Elegir el **nombre del proyecto** y de tu "empresa de servicios informáticos" → **CTM IT Service** (decidido 29/11, logo oficial en `img/`); falta reemplazar `[Nombre de nuestra empresa de servicios]` en `preambulo.tex`
- [x] Tener preparadas las herramientas → VirtualBox 7.2, Packet Tracer 9.0.1, PuTTY (CLI-W10), Excel/LibreOffice y OpenProject (plan cargado, Anexo A + CSV); el diagrama del clúster cubre el rol de Draw.io/Visio

## Fase 1: Planificación del proyecto (punto 2 y metodología)

- [x] Armar el **.xlsx o .ods de actividades** con: Nro, actividad, recursos, tiempo estimado y actividad predecesora → `Planificacion/Plan Actividades FIRULAIS.xlsx` (46 actividades + hito, mejor/peor caso)
- [x] Dividir cada actividad grande en subtareas de **responsabilidad única** (ej.: instalar / configurar / poner en funcionamiento) → WBS 1.1 a 19.6 en 11 fases
- [x] Clasificar las actividades: críticas, dependientes, paralelizables y rutinarias → CPM: 19 en ruta crítica (rojo), el resto con holgura
- [x] Establecer las **metas** del proyecto → Anexo A §2: mejor caso 11/11, peor caso 15/12 (ventana 13–20/12)
- [x] Definir la **metodología de trabajo** (individual o grupal) → grupal de 3 con roles por persona (Anexo A §5)
- [x] Cargar en **Microsoft Project u OpenProject** (plan cargado el 07/09; importación CSV lista):
  - [x] Todas las actividades ordenadas → `Planificacion/OpenProject import actividades.csv`
  - [x] Fechas de inicio y fin para el **mejor caso**
  - [x] Fechas de inicio y fin para el **peor caso**
  - [x] Recursos humanos, hardware y software → Anexo A §5
  - [x] Costo en $ → RRHH $15.000/h (Anexo A §6); hardware/licencias en los presupuestos del punto 1
  - [x] Relaciones de precedencia verificadas → fin-a-comienzo, calculadas con CPM
- [x] Generar el **Diagrama de Gantt** y la **ruta crítica** → `Planificacion/gantt_openproject_firulais.png` (300 ppp) y Anexo A §4
- [x] Exportar a **PDF/A** (300 ppp, con metadatos de autor, fecha y versión) para el **Anexo A** → `Planificacion/Anexo A - Planificacion OpenProject FIRULAIS (PDF-A).pdf` (PDF/A-2, 7 páginas):
  - [x] A.1 Diagrama de Gantt → §4 (página A3 apaisada)
  - [x] A.2 Listado de tareas con recursos → planilla xlsx + Anexo A §3
  - [x] A.3 Rutas críticas → Anexo A §4-5

## Fase 2: Red corporativa (punto 1)

### Planificación física

- [x] Interpretar el **plano AutoCAD** (escalas, distribución, rutas de cableado)
- [x] Identificar zonas críticas: sala de servidores (racks, UPS, refrigeración), puntos de acceso WiFi y puestos de trabajo
- [x] Hacer el **mapeo de equipos** por piso y oficina con simbología **ANSI/TIA-606-B** → hecho en el CAD + **Mapeo_Equipos_ANSI_TIA_606B** de Camila con esquema de rotulado (PB-ADM-WS-01, 1P-CON-WS-01...) (29/11)
- [x] Armar la **tabla de requerimientos por área** (piso, oficina, equipos, puntos de red) → **Tabla_Requerimientos_Cap2** de Camila (29/11) = la del cap. 2 del informe: 73 PCs, 13 impresoras de oficina, 86 puntos; el presupuesto suma las compartidas (25 en red)
- [x] Hacer el **inventario técnico**: 300 PCs, 9 servidores, nodos de red, cableado y accesorios → **Inventario_Tecnico** de Camila (md/xlsx/docx, 29/11): 73 relevadas 13A+39B+8C+11D+2E, 125 puntos con reserva, 25 impresoras en red, 10 racks — consistente con los presupuestos

### Presupuesto

- [x] Calcular el cableado UTP con la fórmula `(puntos_red × 15 m) × 1,2` y poner el código o el cálculo
- [x] Presupuestar cada rubro: → `Presupuestos/presupuesto_cableado_firulais.xlsx` (26/11)
  - [x] Cableado UTP Cat6 — 10 cajas (3.050 m)
  - [x] Fichas RJ45
  - [x] Jacks RJ45
  - [x] Pacheras
  - [x] Racks (3 murales 12U + 1 de piso 42U)
  - [x] Cable canal
  - [x] APs, switches, repetidores y routers 
  - [x] PCs → `Presupuestos/Presupuesto PCs FIRULAIS.pdf` + `Presupuestos/presupuesto_pcs_firulais.xlsx` (73 unidades, $99.300.000; pendiente definir contra los 300 del enunciado)
  - [x] Servidores → `Presupuestos/presupuesto_firulais.xlsx`
  - [x] Impresoras en red → 25 u (cap. 3 del informe)
  - [x] Fotocopiadoras en red → 4 multifunción
  - [x] Plotters en red → 2 u
- [x] Agregar mano de obra, licencias de software y costos logísticos — MO en el presupuesto de cableado; licencias en `Presupuestos/Licencias Software FIRULAIS.pdf` ($41.130.000 el primer año); logística en `Presupuestos/Complementos Presupuesto FIRULAIS.xlsx`
- [x] Cotizar con **3 proveedores** — `Cotizaciones/Cotizaciones FIRULAIS.pdf` (comparativo con firmas; ganador Sistemas del Litoral $119.277.000) + hoja «Cotizaciones 3 prov»
- [x] Entregar el presupuesto en **Excel editable y PDF firmado** → firmados digitalmente los 3 presupuestos (29/11, garabato con herramienta de PDF + datos completados: CTM IT Service como proveedor; sin escaneo físico, el PDF queda como original) — las cotizaciones ya tenían las 6 firmas de las 3 propuestas

### Checklist de implementación

- [x] Fase física: canaletas y racks (norma TIA-568-A, B o D) y certificación de cables (Fluke) → descripta en «Fase física y fase lógica» (cap. 2)
- [x] Fase lógica: **VLANs por departamento** y políticas de compartición → VLANs 21–27 en Packet Tracer y políticas en el cap. 2

## Fase 3: Simulación de red (punto 3)

- [x] Simular **al menos un piso** en Cisco Packet Tracer o GNS3 → Planta Baja completa: 22 bocas, 18 PCs y 4 impresoras (hecho por Thiago)
- [x] Incluir switches, router, VLANs, PCs, servidores y APs → router ISR 2911, switch 2960, VLANs, PCs, SRV-WEB (DNS + HTTP) y **AP-PB-01** en Fa0/23 (VLAN 28, WPA2-PSK) con la tablet TAB-PB-01 (30/11, `PacketTracer/completar_pt.js`)
- [x] Probar la conectividad y sacar capturas → pruebas OK y 8 capturas en el cap. 4 (topología, ipconfig, ping entre VLANs, navegador, show vlan brief, show interfaces trunk, tablet ipconfig y ping) (30/11)
- [x] Guardar el archivo `.pkt` o `.gns3` para entregarlo como anexo → `PacketTracer/Planta baja FIRULAIS.pkt` (con el AP; el original `Planta baja conexiones .pkt` queda en la carpeta de Thiago)

## Fase 4: Mantenimiento y backups (puntos 4, 5 y 6) — hecho por Camila (archivos y manuales en su PC)

### Mantenimiento preventivo (punto 4)

- [x] Redactar objetivo, metas y metodología
- [x] Armar el **.xlsx** con todas las PCs por piso, departamento u oficina, con año de fabricación, último mantenimiento, observaciones y fecha probable del próximo

### Plan de backups (punto 5)

- [x] Redactar objetivo general, metas y metodología
- [x] Armar el **.xlsx** con los tipos de backup por equipo, piso y oficina
- [x] **Instalar e implementar** una herramienta de backup automática para clientes y documentarla
- [x] **Instalar e implementar** una herramienta de backup para servidores y documentarla

### Mantenimiento correctivo (punto 6)

- [x] Redactar objetivo general, metas y metodología
- [x] Armar el **.xlsx** de piezas y repuestos según fabricante y placa madre (RAM, placas de red, etc.)
- [x] Manual de procedimientos de **reparación o cambio** de:
  - [x] Placa madre
  - [x] Módulos de memoria
  - [x] Discos SSD o HDD
  - [x] Placas de red
  - [x] Placa de video
  - [x] Fuentes (cambio de capacitores)
- [x] Manual de procedimientos de **diagnóstico de fallas** en:
  - [x] Placa madre
  - [x] Memorias
  - [x] Discos
  - [x] Placa de video
  - [x] Placas de red
  - [x] Fuentes
  - [x] Drivers
  - [x] Pantallazo azul
  - [x] Reinicios de PC
  - [x] Pérdida de datos

## Fase 5: Instalación de aplicaciones (punto 7) — hecho por Camila (capturas en su PC)

Para cada una: **instalación documentada con capturas y una explicación de qué es y para qué sirve**.

- [x] Microsoft Office
- [x] OpenOffice
- [x] Antivirus para clientes
- [x] GlassWire Network Security
- [x] Lightshot
- [x] f.lux
- [x] AutoCAD
- [x] Visual Studio Code
- [x] Visual Studio 2022
- [x] Photoshop Elements 12
- [x] pgAdmin
- [x] MySQL Workbench
- [x] DB Browser for SQLite/SQLCipher

## Fase 6: Windows Server + Active Directory (punto 8)

- [x] Crear la VM Windows Server con **dos particiones**: C:\\ para el SO y D:\\ para datos
- [x] Asignar **IP estática** (ej. 192.168.1.10/24) y documentar gateway y DNS
- [x] Instalar y configurar **Active Directory** (dominio ej. `firulais.local`)
- [x] Crear **OUs por departamento** (ej. `OU=Ventas,DC=firulais,DC=local`)
- [x] Crear **usuarios y grupos** por sector, piso o departamento
- [x] En D:\\ crear las **carpetas públicas** por departamento (ej. `\\Server\Publicos\Ventas`)
- [x] En D:\\ crear las **carpetas privadas** por usuario (ej. `\\Server\Privados\UsuarioA`)
- [x] Asignar **permisos NTFS y de compartición**
- [x] Configurar la placa de red en los clientes y unirlos al dominio
- [x] Hacer **pruebas de ping** servidor-clientes
- [x] Verificar el acceso a recursos públicos y privados y a las **unidades de red mapeadas**
- [x] **Evidencias a incluir**:
  - [x] Configuración de IP en servidor y clientes
  - [x] Pings exitosos
  - [x] Pestaña "Seguridad" de las carpetas
  - [x] Estructura de OUs y grupos
  - [x] Problemas encontrados y soluciones aplicadas
  - [x] Capturas en `evidencias/punto8/` (`net use`, `P:`/`H:`, NTFS denegado, GPO)
- [x] Pasar el punto 8 al informe LaTeX → cap. «Windows Server y Active Directory» (29/11)

## Fase 7: Clúster de Windows Server (punto 9) — terminada ✅ (29/11, Mateo)

- [x] Tener **2 servidores** Windows Server (Standard o Datacenter) en el mismo dominio AD con IPs estáticas → `SRV-DC02` (.11) y `SRV-CL01` (.21)
- [x] Configurar el **almacenamiento compartido** (iSCSI, SAN o SAS) → LIO/targetcli en `SRV-STG`, LUN de 40 GB sobre `/dev/sdb`
- [x] Instalar el rol **Failover Clustering** en ambos nodos
- [x] Ejecutar el **Asistente de Validación** y capturar el resultado exitoso (`ClusterConditionallyApproved`; solo avisos de red y quórum del lab)
- [x] Crear el clúster `CLUS-FIRULAIS`, IP `192.168.10.55` (el enunciado ejemplifica `.50`), nodos `SRV-DC02` y `SRV-CL01`, y documentar el comando `New-Cluster`
- [x] Habilitar **Cluster Shared Volumes (CSV)** → `C:\ClusterStorage\Volume1`
- [x] Configurar la réplica con **DFS Replication** (`RG-FIRULAIS` sobre `C:\ReplicaFIRULAIS\Datos`; Storage Replica no está disponible en Standard Evaluation)
- [x] Hacer la **prueba de failover** (mover el CSV y detener un nodo; el volumen sigue online en el sobreviviente) y redactar el reporte
- [x] Hacer el **diagrama de arquitectura** del clúster → PNG 300 ppp con dominio, nodos, VIP, iSCSI/SCSI-3, DFS-R y cliente (29/11); integrado al cap. del clúster del informe
- [x] Armar la **guía detallada** (PDF) con capturas, comandos PowerShell y explicación del uso del clúster → `Guias/Guia_Cluster_Windows_CTM.pdf` (9 páginas, 29/11): arquitectura con diagrama, iSCSI/SCSI-3 APTPL, validación, creación, CSV, DFS-R, failover y manual de operación, con las 7 capturas de evidencias/punto9
- [x] Pasar el punto 9 al informe LaTeX → cap. «Clúster de Windows Server» (29/11)

## Fase 8: Servidor de base de datos (punto 10)

- [x] Instalar **Ubuntu Server** y documentarlo → SRV-DB 192.168.20.17, Ubuntu 26.04.1 (cap. 6 e `informe_servidor_bd_y_web.md`)
- [x] Instalar y configurar **SSH** → acceso por clave
- [x] Instalar y configurar **MySQL, MariaDB o PostgreSQL**, **todo desde Windows vía PuTTY**, documentando cada paso → MariaDB 11.8 escuchando en la red, UFW con el 3306 abierto solo para SRV-WEB y la base de la app migrada; capturas de PuTTY desde Windows hechas (30/11)
- [x] Configurar el **clúster del servidor de BD** → **hecho por Thiago el 30/11 (17:40)**, probado ante la caída de un nodo; documentado en el cap. 6 (sección «Clúster de base de datos y balanceo»), con la guía `Guias/Guia_Cluster_BD_y_Balanceador_FIRULAIS.md` (clon `SRV-DB02` `.22`, Galera + garbd en SRV-WEB, HAProxy + Keepalived VIP `.25`). AppArmor de MariaDB desactivado en los dos nodos (bloqueaba el SST). Documentado con las salidas de consola de las pruebas
- [x] Documentar la sincronización del servicio web y el **balanceador de carga** para aplicaciones web → HAProxy en ambos nodos BD: `VIP:3306` → Galera y `VIP:80` → SRV-WEB; la app ya apunta a la VIP (`conectar-cluster`, 30/11)

## Fase 9: VoIP (punto 11)

- [x] Instalar **Asterisk, Elastix** u otra alternativa de software → SRV-VOIP 10.0.0.20, Asterisk 22.5.2 (instalación desatendida)
- [x] Configurar extensiones y troncales → internos 101–103, buzón (`*97`) y eco (600); **troncal SIP** (29/11) con un proveedor simulado (Asterisk en Podman): registro, salida con 0 + número y entrada por el DID 2966400100 → 101. `Informe/scripts/setup-troncal.sh`, prueba `prueba_troncal.py` (saliente 157/157 paquetes de eco, entrante atendida) y 3 capturas en el cap. 7
- [x] Hacer una **guía detallada** de instalación, configuración y puesta en marcha → cap. 7 e `informe_voip.md` (en la PC de Thiago)
- [x] Hacer **pruebas de funcionamiento** (llamadas entre extensiones) con capturas → 5 pruebas automáticas OK y llamada real 101 → celular con Linphone (102) atendida el 24/11 (15 s en el CDR); el 30/11 se repitió con capturas: Linphone en Windows (101) y celular (102), eco, llamada atendida y buzón con `*97`

## Fase 10: Firewall (punto 12)

- [x] Elegir e instalar **MikroTik, IPCop, Coyote o pfSense** → SRV-FW con pfSense 2.7.2 (hecho por Thiago)
- [x] Configurar interfaces, reglas, NAT, etc. → WAN por DHCP, LAN 192.168.30.1 con DHCP, NAT, bloqueos y port forward
- [x] Hacer una **guía detallada** de instalación y configuración → cap. 8 e `informe_firewall.md` (en la PC de Thiago)
- [x] Hacer y documentar las **pruebas de funcionamiento** → 11 pruebas con capturas
- [x] Cambiar la contraseña de fábrica del `admin` del panel web → cambiada por Thiago el 29/11 (guardada en KeePassXC); la de fábrica ya no entra. Capturas del panel (Dashboard, reglas WAN/LAN, NAT y registro) en el cap. 8

## Fase 11: Servidor de correo (punto 13) — hecho ✅ (26/11, Thiago) → cap. «Servidor de correo» (08b)

- [x] Instalar **CentOS 8, 9 o 10** → VM `SRV-MAIL` con CentOS Stream 10 (kickstart en CD `OEMDRV`)
- [x] Configurar la placa de red y documentar la IP → 10.0.0.21/24
- [x] Pruebas de conectividad y **trazado de IP** (traceroute) → captura `mail-01-red-y-traza`
- [x] Instalar y configurar SSH → por clave, con firewalld y fail2ban
- [x] Hacer todo **desde Windows con PuTTY** → se administró por SSH desde la PC de administración (Linux); el 30/11 se agregaron las capturas de PuTTY desde una PC con Windows en los 5 servidores (cap. 5 y 10)
- [x] Habilitar el usuario **root** con nueva contraseña (por consola) → captura `mail-02-root-consola`
- [x] Instalar, configurar y poner en funcionamiento el **servicio de correo** → Postfix 3.8 + Dovecot 2.3, casillas ventas/soporte/hermes
- [x] **Probar el intercambio de correos** entre clientes → de ventas a soporte y lectura por IMAPS (captura `mail-04-intercambio`)

## Fase 12: Servidor Samba (punto 14) — terminado ✅ (27/11, Mateo)

- [x] Instalar **CentOS 8, 9 o 10** → VM `SRV-SMB` (26/11: 2 vCPU, 2 GB, 25 GB, interna `firulais-lan` + NAT) con **CentOS Stream 10** instalado desde `~/Descargas/iso's/CentOS-Stream-10-latest-x86_64-dvd1.iso` (10,9 GB, offline). Config asistida con `Guias/srv_smb_setup.sh`
- [x] Configurar la IP, hacer pruebas de conectividad y trazado → `192.168.10.40/24`, DNS `192.168.10.10` (DC01)
- [x] Instalar y configurar SSH (desde Windows con PuTTY) → sshd activo + firewall; PuTTY desde CLI-W10 con capturas (putty.exe portable por `\\vboxsvr\descargas`)
- [x] Habilitar root con nueva contraseña (por consola) → `sudo passwd root` en la consola de VirtualBox
- [x] Instalar, configurar y poner en funcionamiento **Samba** → Samba 4.24.5 con `Publicos` (grupo `samba`) y `Privados` (mgomez, jperez), SELinux, `smb`/`nmb` habilitados, `testparm` validado
- [x] **Probar el intercambio de archivos** entre varios clientes → Windows: `\\192.168.10.40\Publicos` como mgomez, `net use S:` + `dir S:` (tras resolver el error 1219: sesión previa de otro usuario, se limpió con `net use * /delete` + IPC$); Linux: `smbclient` OK; `smbstatus` con sesiones. Capturas en `evidencias/punto14/` (8: 01 a 08, guía completa 29/11)

## Fase 13: Servidor web (punto 15)

- [x] Instalar **Ubuntu Server** → SRV-WEB 192.168.20.18, Ubuntu 26.04.1
- [x] Configurar la IP, pruebas de conectividad y trazado → netplan con IP fija; ping y trazado hacia SRV-DB e Internet
- [x] Habilitar root con nueva contraseña (por consola) → hecho el 29/11 en la consola de SRV-WEB, probado con `su -` (captura `web-root-consola`, cap. 9)
- [x] Instalar y configurar SSH (desde Windows con PuTTY) → SSH con clave; capturas de PuTTY desde Windows hechas (30/11, con IP temporal 10.0.0.17/.18)
- [x] Instalar **NGINX** → 1.28.3
- [x] Instalar **PHP** → 8.5-FPM
- [x] **Probar el servidor** con la aplicación web del punto 17 → app desplegada, conectada a SRV-DB y con capturas en `img-servidores/`

## Fase 14: Servidor FTP (punto 16)

- [x] Instalar **Ubuntu Server** → SRV-FTP 10.0.0.19
- [x] Configurar la IP, pruebas de conectividad y trazado → con captura del trazado
- [x] Habilitar root con nueva contraseña (por consola) → hecho (captura `ftp-07-root-consola`, cap. 10)
- [x] Instalar y configurar SSH (desde Windows con PuTTY) → SSH reforzado (`PermitRootLogin no`, `AllowUsers`); capturas de PuTTY desde Windows hechas (30/11)
- [x] Instalar, configurar y poner en funcionamiento el **servidor FTP** → vsftpd con FTPS obligatorio, chroot, modo pasivo, UFW y fail2ban
- [x] Instalar y configurar un **cliente FTP en Windows** → FileZilla en una PC con Windows (30/11): gestor de sitios, certificado, FTPS con TLS 1.3 (4 capturas)
- [x] **Probar la subida y bajada** de archivos → 10 pruebas OK desde la PC de administración y, el 30/11, subida y bajada con FileZilla desde Windows (`OK UPLOAD` / `OK DOWNLOAD` en el log)

Si ya tenés VMs de Ubuntu con Nginx o FTP de trabajos anteriores, podés reutilizarlas como base, pero rehacé las capturas con los datos de este proyecto.

## Fase 15: Sistema web (punto 17)

- [x] Definir con tus palabras (con fuentes): → cap. 11 del informe, citado en APA
  - [x] Sistema en despliegue
  - [x] Sistema MVC
  - [x] CSS
  - [x] HTML
  - [x] JavaScript
  - [x] PHP
- [x] Definir el **producto software** con una descripción breve de qué problema resuelve → FIRULAIS · Gestión IT (inventario, incidencias, mantenimiento, préstamos y repuestos)
- [x] Elegir y justificar la **metodología** (Cascada, Prototipado, Espiral, Incremental o Scrum) → prototipado + incremental
- [x] Armar la planificación de tiempos según la metodología → tabla de incrementos con recursos y tiempos
- [x] Identificar los **actores** del sistema → admin, técnico y empleado
- [x] Elegir el **motor de base de datos** (será el del servidor del punto 10) → MariaDB
- [x] Hacer el **diagrama entidad-relación**
- [x] Instalar y configurar **XAMPP** y especificar la versión de PHP (la misma que en el servidor web) → explicado en el informe; probado el 30/11 en Windows con 3 capturas (panel, phpMyAdmin y el sistema en localhost)
- [x] Desarrollar el sistema y **documentar todo el proceso** (tiempos, actividades, recursos) → `~/app-dai` con tests (API, end-to-end y accesibilidad), en GitHub, con README, arquitectura, manual y guía de despliegue

## Fase 16: Agente de IA con Hermes (punto 18)

- [x] Desplegar la **VM Ubuntu Server**
- [x] Instalar el **framework Hermes**
- [x] Integrar un **modelo de lenguaje** (Ollama local o una API REST externa) → externo, por API REST
- [x] Configurar la **recepción de correos** con adjuntos de texto/PDF (IMAP o similar) → webhook de Make.com / Brevo a través de ngrok
- [x] Hacer que el agente **extraiga el contenido** de los adjuntos → PyMuPDF en `hermes_bridge.py`
- [x] Generar el **resumen automático** con el LLM
- [x] **Enviar el resumen** por la API de WhatsApp o Telegram → por **Discord** (mensaje directo), que también es válido. Token nuevo del bot cargado el 30/11: el resumen y el PDF llegan por DM (captura en el cap. 12)
- [x] Documentar los **pasos técnicos y la arquitectura** (diagrama del flujo completo) → cap. 12
- [x] Documentar las **consideraciones de seguridad** (manejo de API keys, validación de adjuntos, permisos mínimos, firewall, etc.)
- [x] Documentar las **consideraciones de rendimiento** (tamaño del modelo, recursos de la VM, colas, límites de la API)
- [x] Probar el flujo completo de punta a punta con capturas → 26/11 (respaldo por correo) y 30/11 con Discord funcionando (registro del servicio + DM del bot)

## Fase 17: Armado del documento final y control de calidad — informe compilado ✅ (30/11); falta revisión final e impresión

### Estructura obligatoria

- [x] **Portada**: logo, nombre del proyecto, integrantes, fecha de entrega → `preambulo.tex` completo (29/11): empresa CTM IT Service, 3 integrantes, Lic. Hugo Omar Arias, ciclo 2026, escuela y fecha 13/12
- [x] **Índice** con numeración jerárquica y paginación exacta → lo genera LaTeX al compilar
- [x] **Introducción técnica**: los criterios técnicos que va a aplicar la empresa de servicios → cap. 1
- [ ] Desarrollo de los **20 puntos**, cada uno con sus ítems pedidos → todos los capítulos integrados y la tabla de alcance de la introducción actualizada (29/11). Los 5 recuadros naranjas de capturas desde Windows quedaron resueltos el 30/11 (PuTTY, Linphone, FileZilla y XAMPP)
- [x] **Conclusión final** → cap. 14 del informe
- [x] **Glosario** (punto 19) → cap. 15 del informe
- [x] **Bibliografía** en normas APA 7.ª edición (punto 20) → biblatex-apa (`referencias.bib`)
- [x] **Anexos**: planos reales de las 4 plantas, Gantt, Anexo A de planificación, manuales e inventarios de Camila y script de Samba — integrados al LaTeX (29/11)

### Control de calidad

- [ ] Citas y referencias de todas las fuentes consultadas → 29/11: se agregaron fuentes APA para planificación, backups, AD, clúster y Samba (biber sin citas sin definir); faltan fuentes en mantenimiento preventivo/correctivo y aplicaciones
- [ ] Redacción clara y comprensible
- [ ] Revisión ortográfica completa
- [ ] Verificar que cada punto tenga **todos** sus ítems
- [ ] Revisar que el formato sea uniforme en todo el documento
- [ ] Exportar a **PDF** → el informe compila sin errores con `latexmk` (podman `texlive/texlive`); `Informe_Final_FIRULAIS_Overleaf_v3.zip` listo para Overleaf
- [x] Revisar el PDF → portada con logo del colegio, 0 placeholders, 0 recuadros pendientes, bibliografía APA generada y todas las referencias resueltas (30/11)
- [ ] Entregar el PDF más los archivos adicionales (.xlsx, .pkt, etc.) **antes del 20/12**

## Cronograma sugerido

Quedan unas 6 semanas hasta la entrega; esta es una distribución posible de las fases.

| Semana | Fases |
| --- | --- |
| 2 al 8 nov | 0, 1 y 2 (organización, planificación, red y presupuesto) |
| 9 al 15 nov | 3, 4 y 5 (simulación, mantenimiento, backups y aplicaciones) |
| 16 al 22 nov | 6 y 7 (Active Directory y clúster) |
| 23 al 29 nov | 8, 13 y 14 (BD, web y FTP) |
| 30 nov al 6 dic | 9, 10, 11 y 12 (VoIP, firewall, correo y Samba) |
| 7 al 13 dic | 15 y 16 (sistema web y agente Hermes) |
| 14 al 20 dic | 17 (armado, revisión y entrega) |
