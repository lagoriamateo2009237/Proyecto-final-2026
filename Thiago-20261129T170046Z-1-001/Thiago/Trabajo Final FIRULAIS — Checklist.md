# Checklist – Trabajo Final FIRULAIS SRL

Nov 2, 2026 · @mateo · actualizado **26/11/2026** (noche): correo + Hermes, presupuesto con 3 proveedores, root en FTP y AP de Packet Tracer

## Resumen

El trabajo final se entrega en **PDF** entre el **13/12 y el 20/12/2026**, y cada punto exige documentar con capturas de pantalla, así que conviene sacarlas mientras hacés cada tarea.

- Tildá cada casilla a medida que avanzás.
- Los servidores (fases 6 a 14) son lo que más tiempo lleva: conviene arrancarlos pronto.
- Andá armando el documento final mientras trabajás, en lugar de dejarlo todo para el final.

> **Estado al 26/11.** Hechos: red y presupuesto (fase 2), Packet Tracer (3), AD y clúster (6 y 7), BD, VoIP, firewall, web y FTP (8, 9, 10, 13 y 14), sistema web (15), Hermes (16, completo) y casi toda la estructura del informe LaTeX (17). El 26/11 se sumaron el servidor de correo con Hermes adentro (11 y 16), el presupuesto corregido con 3 proveedores y root en SRV-FTP. Falta todo: organización y planificación (fases 0 y 1), mantenimiento y backups (4), aplicaciones (5) y Samba (12). Pendientes cortos: correr `agregar_ap.js` en Packet Tracer, root en SRV-WEB y SRV-DB (falta la clave sudo), token nuevo del bot de Discord. Capturas que faltan sacar desde Windows: PuTTY, FileZilla, Linphone, XAMPP y Packet Tracer. Los cuadros naranjas «Captura a agregar» del informe LaTeX marcan dónde va cada una.

## Fase 0: Organización del equipo y herramientas

- [x] Definir si trabajás **individual** o en **grupo (3 o 4 integrantes)** → grupal: el informe está en plural y la portada tiene 4 integrantes
- [ ] Si es grupal: repartir roles según habilidades (matriz de habilidades) y elegir un **Director de Proyecto**
- [ ] Si es grupal: redactar el **contrato entre integrantes** (qué pasa con la documentación y las VMs si alguien se retira)
- [ ] Crear el **repositorio centralizado** (GitHub o Google Drive) con permisos de edición grupal → por ahora solo está el repo de la app (`nievesthiago24108/firulais-gestion-it`)
- [ ] Configurar un **gestor de contraseñas compartido** (Bitwarden o LastPass)
- [ ] Acordar que la documentación se actualiza **todos los días**
- [ ] Definir reuniones semanales y llevar **actas** (objetivos cumplidos, tareas pendientes, decisiones clave)
- [ ] Definir los objetivos con método **SMART**
- [ ] Elegir el **nombre del proyecto** y de tu "empresa de servicios informáticos" → en `preambulo.tex` sigue `[Nombre de nuestra empresa de servicios]`
- [ ] Tener preparadas las herramientas: VirtualBox o VMware, Packet Tracer o GNS3, Draw.io o Visio, Microsoft Project u OpenProject, PuTTY, Excel o LibreOffice → listos VirtualBox, Packet Tracer 9.0.1 y LibreOffice; faltan OpenProject y Draw.io, y PuTTY en Windows

## Fase 1: Planificación del proyecto (punto 2 y metodología)

- [ ] Armar el **.xlsx o .ods de actividades** con: Nro, actividad, recursos, tiempo estimado y actividad predecesora
- [ ] Dividir cada actividad grande en subtareas de **responsabilidad única** (ej.: instalar / configurar / poner en funcionamiento)
- [ ] Clasificar las actividades: críticas, dependientes, paralelizables y rutinarias
- [ ] Establecer las **metas** del proyecto
- [ ] Definir la **metodología de trabajo** (individual o grupal)
- [ ] Cargar en **Microsoft Project u OpenProject**:
  - [ ] Todas las actividades ordenadas
  - [ ] Fechas de inicio y fin para el **mejor caso**
  - [ ] Fechas de inicio y fin para el **peor caso**
  - [ ] Recursos humanos, hardware y software
  - [ ] Costo en $
  - [ ] Relaciones de precedencia verificadas
- [ ] Generar el **Diagrama de Gantt** y la **ruta crítica**
- [ ] Exportar a **PDF/A** (300 ppp, con metadatos de autor, fecha y versión) para el **Anexo A**:
  - [ ] A.1 Diagrama de Gantt
  - [ ] A.2 Listado de tareas con recursos
  - [ ] A.3 Rutas críticas

## Fase 2: Red corporativa (punto 1)

### Planificación física

- [x] Interpretar el **plano AutoCAD** (escalas, distribución, rutas de cableado)
- [x] Identificar zonas críticas: sala de servidores (racks, UPS, refrigeración), puntos de acceso WiFi y puestos de trabajo
- [x] Hacer el **mapeo de equipos** por piso y oficina con simbología **ANSI/TIA-606-B** (AutoCAD, Lucidchart o Visio)
- [x] Armar la **tabla de requerimientos por área** (piso, oficina, equipos, puntos de red, notas como cableado blindado) → tabla «Requerimientos de red por piso y oficina» en el cap. 2 del informe (73 PCs, 13 impresoras, 86 puntos)
- [x] Hacer el **inventario técnico**: 300 PCs, 9 servidores, nodos de red, cableado y accesorios

### Presupuesto

- [x] Calcular el cableado UTP con la fórmula `(puntos_red × 15 m) × 1,2` y poner el código o el cálculo
- [x] Presupuestar cada rubro:
  - [x] Cableado UTP Cat6
  - [x] Fichas RJ45
  - [x] Jacks RJ45
  - [x] Pacheras
  - [x] Racks
  - [x] Cable canal
  - [x] APs, switches, repetidores y routers
  - [x] PCs
  - [x] Servidores
  - [x] Impresoras en red → 7 láser (las 13 bocas de impresión del plano: 7 impresoras + 4 multifunción + 2 plotters)
  - [x] Fotocopiadoras en red → 4 multifunción, una por planta
  - [x] Plotters en red → 2 (Dirección de Obras e Ingeniero Jefe)
- [x] Agregar mano de obra, licencias de software y costos logísticos (transporte, almacenamiento) → hoja «Otros costos»: licencias $69,7 M, mano de obra $4,6 M, logística $5,3 M
- [x] Cotizar con **3 proveedores** → hoja «Cotizaciones» (25 rubros con enlaces, 26/11) y tabla en el cap. 3. Total: **$254.731.002** con IVA
- [ ] Entregar el presupuesto en **Excel editable y PDF firmado** → Excel y `presupuesto_firulais.pdf` (7 págs.) listos; **falta firmarlo**

### Checklist de implementación

- [x] Fase física: canaletas y racks (norma TIA-568-A, B o D) y certificación de cables (Fluke) → descripta en «Fase física y fase lógica» (cap. 2)
- [x] Fase lógica: **VLANs por departamento** y políticas de compartición → VLANs 21–27 en Packet Tracer y políticas en el cap. 2

## Fase 3: Simulación de red (punto 3)

- [x] Simular **al menos un piso** en Cisco Packet Tracer o GNS3 → Planta Baja completa: 22 bocas, 18 PCs y 4 impresoras
- [ ] Incluir switches, router, VLANs, PCs, servidores y APs → AP-PB-01 en Fa0/23, VLAN 28 Wi-Fi + tablet: script `packet-tracer/agregar_ap.js` e informe listos; **falta correrlo en Packet Tracer y guardar el .pkt**
- [ ] Probar la conectividad y sacar capturas → las 10 pruebas dan OK (cap. 4); faltan las capturas
- [x] Guardar el archivo `.pkt` o `.gns3` para entregarlo como anexo → `Planta baja conexiones .pkt`

## Fase 4: Mantenimiento y backups (puntos 4, 5 y 6)

### Mantenimiento preventivo (punto 4)

- [ ] Redactar objetivo, metas y metodología
- [ ] Armar el **.xlsx** con todas las PCs por piso, departamento u oficina, con año de fabricación, último mantenimiento, observaciones y fecha probable del próximo

### Plan de backups (punto 5)

- [ ] Redactar objetivo general, metas y metodología
- [ ] Armar el **.xlsx** con los tipos de backup por equipo, piso y oficina
- [ ] **Instalar e implementar** una herramienta de backup automática para clientes y documentarla
- [ ] **Instalar e implementar** una herramienta de backup para servidores y documentarla

### Mantenimiento correctivo (punto 6)

- [ ] Redactar objetivo general, metas y metodología
- [ ] Armar el **.xlsx** de piezas y repuestos según fabricante y placa madre (RAM, placas de red, etc.)
- [ ] Manual de procedimientos de **reparación o cambio** de:
  - [ ] Placa madre
  - [ ] Módulos de memoria
  - [ ] Discos SSD o HDD
  - [ ] Placas de red
  - [ ] Placa de video
  - [ ] Fuentes (cambio de capacitores)
- [ ] Manual de procedimientos de **diagnóstico de fallas** en:
  - [ ] Placa madre
  - [ ] Memorias
  - [ ] Discos
  - [ ] Placa de video
  - [ ] Placas de red
  - [ ] Fuentes
  - [ ] Drivers
  - [ ] Pantallazo azul
  - [ ] Reinicios de PC
  - [ ] Pérdida de datos

## Fase 5: Instalación de aplicaciones (punto 7)

Para cada una: **instalación documentada con capturas y una explicación de qué es y para qué sirve**.

- [ ] Microsoft Office
- [ ] OpenOffice
- [ ] Antivirus para clientes
- [ ] GlassWire Network Security
- [ ] Lightshot
- [ ] f.lux
- [ ] AutoCAD
- [ ] Visual Studio Code
- [ ] Visual Studio 2022
- [ ] Photoshop Elements 12
- [ ] pgAdmin
- [ ] MySQL Workbench
- [ ] DB Browser for SQLite/SQLCipher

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
- [ ] Pasar el punto 8 al informe LaTeX (todavía no tiene capítulo de AD)

## Fase 7: Clúster de Windows Server (punto 9)

- [x] Tener **2 servidores** Windows Server (Standard o Datacenter) en el mismo dominio AD con IPs estáticas → `SRV-DC02` (.11) y `SRV-CL01` (.21)
- [x] Configurar el **almacenamiento compartido** (iSCSI, SAN o SAS) → LIO/targetcli en `SRV-STG`, LUN de 40 GB sobre `/dev/sdb`
- [x] Instalar el rol **Failover Clustering** en ambos nodos
- [x] Ejecutar el **Asistente de Validación** y capturar el resultado exitoso (`ClusterConditionallyApproved`; solo avisos de red y quórum del lab)
- [x] Crear el clúster `CLUS-FIRULAIS`, IP `192.168.10.55` (el enunciado ejemplifica `.50`), nodos `SRV-DC02` y `SRV-CL01`, y documentar el comando `New-Cluster`
- [x] Habilitar **Cluster Shared Volumes (CSV)** → `C:\ClusterStorage\Volume1`
- [x] Configurar la réplica con **DFS Replication** (`RG-FIRULAIS` sobre `C:\ReplicaFIRULAIS\Datos`; Storage Replica no está disponible en Standard Evaluation)
- [x] Hacer la **prueba de failover** (mover el CSV y detener un nodo; el volumen sigue online en el sobreviviente) y redactar el reporte
- [ ] Hacer el **diagrama de arquitectura** del clúster (Draw.io o Visio)
- [ ] Armar la **guía detallada** (PDF) con capturas, comandos PowerShell y explicación del uso del clúster
- [ ] Pasar el punto 9 al informe LaTeX (todavía no tiene capítulo del clúster)

## Fase 8: Servidor de base de datos (punto 10)

- [x] Instalar **Ubuntu Server** y documentarlo → SRV-DB 192.168.20.17, Ubuntu 26.04.1 (cap. 6 e `informe_servidor_bd_y_web.md`)
- [x] Instalar y configurar **SSH** → acceso por clave
- [x] Instalar y configurar **MySQL, MariaDB o PostgreSQL**, **todo desde Windows vía PuTTY**, documentando cada paso → MariaDB 11.8 escuchando en la red, UFW con el 3306 abierto solo para SRV-WEB y la base de la app migrada; **faltan las capturas de PuTTY desde Windows**
- [ ] Configurar el **clúster del servidor de BD** (guía o manual del uso del clúster) → solo está la propuesta en el informe (Galera); hay un único nodo
- [ ] Documentar la sincronización del servicio web y el **balanceador de carga** para aplicaciones web → solo la propuesta (HAProxy)

## Fase 9: VoIP (punto 11)

- [x] Instalar **Asterisk, Elastix** u otra alternativa de software → SRV-VOIP 10.0.0.20, Asterisk 22.5.2 (instalación desatendida)
- [ ] Configurar extensiones y troncales → internos 101–103, buzón (`*97`) y eco (600) hechos; **falta la troncal**
- [x] Hacer una **guía detallada** de instalación, configuración y puesta en marcha → cap. 7 e `informe_voip.md`
- [x] Hacer **pruebas de funcionamiento** (llamadas entre extensiones) con capturas → 5 pruebas automáticas OK y llamada real 101 → celular con Linphone (102) atendida el 24/11 (15 s en el CDR); faltan las capturas desde Linphone

## Fase 10: Firewall (punto 12)

- [x] Elegir e instalar **MikroTik, IPCop, Coyote o pfSense** → SRV-FW con pfSense 2.7.2
- [x] Configurar interfaces, reglas, NAT, etc. → WAN por DHCP, LAN 192.168.30.1 con DHCP, NAT, bloqueos y port forward
- [x] Hacer una **guía detallada** de instalación y configuración → cap. 8 e `informe_firewall.md`
- [x] Hacer y documentar las **pruebas de funcionamiento** → 11 pruebas con capturas
- [ ] Cambiar la contraseña de fábrica del `admin` del panel web

## Fase 11: Servidor de correo (punto 13)

- [x] Instalar **CentOS 8, 9 o 10** → SRV-MAIL con CentOS Stream 10, instalación desatendida con kickstart (cap. 8b e `informe_correo.md`)
- [x] Configurar la placa de red y documentar la IP → 10.0.0.21/24 fija (NetworkManager)
- [x] Pruebas de conectividad y **trazado de IP** (traceroute) → con captura
- [x] Instalar y configurar SSH → `PermitRootLogin no`, `AllowUsers firulais`
- [ ] Hacer todo **desde Windows con PuTTY** → se administró por SSH desde Linux; faltan las capturas de PuTTY desde Windows
- [x] Habilitar el usuario **root** con nueva contraseña (por consola) → con captura
- [x] Instalar, configurar y poner en funcionamiento el **servicio de correo** → Postfix (25/587 con TLS y SASL) + Dovecot (IMAPS 993), firewalld, fail2ban
- [x] **Probar el intercambio de correos** entre clientes → ventas → soporte (curl desde la PC) y soporte → ventas (s-nail); 8 pruebas OK

## Fase 12: Servidor Samba (punto 14)

- [ ] Instalar **CentOS 8, 9 o 10**
- [ ] Configurar la IP, hacer pruebas de conectividad y trazado
- [ ] Instalar y configurar SSH (desde Windows con PuTTY)
- [ ] Habilitar root con nueva contraseña (por consola)
- [ ] Instalar, configurar y poner en funcionamiento **Samba**
- [ ] **Probar el intercambio de archivos** entre varios clientes

## Fase 13: Servidor web (punto 15)

- [x] Instalar **Ubuntu Server** → SRV-WEB 192.168.20.18, Ubuntu 26.04.1
- [x] Configurar la IP, pruebas de conectividad y trazado → netplan con IP fija; ping y trazado hacia SRV-DB e Internet
- [ ] Habilitar root con nueva contraseña (por consola) → el procedimiento está en el cap. 5; falta hacerlo y capturarlo
- [x] Instalar y configurar SSH (desde Windows con PuTTY) → SSH con clave; faltan las capturas de PuTTY desde Windows
- [x] Instalar **NGINX** → 1.28.3
- [x] Instalar **PHP** → 8.5-FPM
- [x] **Probar el servidor** con la aplicación web del punto 17 → app desplegada, conectada a SRV-DB y con capturas en `img-servidores/`

## Fase 14: Servidor FTP (punto 16)

- [x] Instalar **Ubuntu Server** → SRV-FTP 10.0.0.19
- [x] Configurar la IP, pruebas de conectividad y trazado → con captura del trazado
- [x] Habilitar root con nueva contraseña (por consola) → hecho el 26/11 con captura (`ftp-07-root-consola.png`)
- [x] Instalar y configurar SSH (desde Windows con PuTTY) → SSH reforzado (`PermitRootLogin no`, `AllowUsers`); faltan las capturas de PuTTY desde Windows
- [x] Instalar, configurar y poner en funcionamiento el **servidor FTP** → vsftpd con FTPS obligatorio, chroot, modo pasivo, UFW y fail2ban
- [ ] Instalar y configurar un **cliente FTP en Windows** → la guía de FileZilla está escrita; falta hacerlo y capturarlo
- [x] **Probar la subida y bajada** de archivos → 10 pruebas OK desde la PC de administración; falta repetirlas con FileZilla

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
- [x] Instalar y configurar **XAMPP** y especificar la versión de PHP (la misma que en el servidor web) → explicado en el informe; faltan las capturas de XAMPP
- [x] Desarrollar el sistema y **documentar todo el proceso** (tiempos, actividades, recursos) → `~/app-dai` con tests (API, end-to-end y accesibilidad), en GitHub, con README, arquitectura, manual y guía de despliegue

## Fase 16: Agente de IA con Hermes (punto 18)

- [x] Desplegar la **VM Ubuntu Server** → desde el 26/11 corre dentro de SRV-MAIL (CentOS Stream 10), junto al correo
- [x] Instalar el **framework Hermes**
- [x] Integrar un **modelo de lenguaje** (Ollama local o una API REST externa) → externo, por API REST
- [x] Configurar la **recepción de correos** con adjuntos de texto/PDF (IMAP o similar) → IMAPS a su propia casilla `hermes@firulais.local` (antes: Make.com + ngrok)
- [x] Hacer que el agente **extraiga el contenido** de los adjuntos → PyMuPDF en `hermes_mail.py` (servicio `hermes-mail`)
- [x] Generar el **resumen automático** con el LLM
- [x] **Enviar el resumen** por la API de WhatsApp o Telegram → por **Discord** (mensaje directo), que también es válido; con respaldo por correo. ⚠ El token del bot está revocado (401): generar uno nuevo y cargarlo en `/etc/hermes-mail.env`
- [x] Documentar los **pasos técnicos y la arquitectura** (diagrama del flujo completo) → cap. 12
- [x] Documentar las **consideraciones de seguridad** (manejo de API keys, validación de adjuntos, permisos mínimos, firewall, etc.)
- [x] Documentar las **consideraciones de rendimiento** (tamaño del modelo, recursos de la VM, colas, límites de la API)
- [x] Probar el flujo completo de punta a punta con capturas → 26/11: PDF → resumen de 782 caracteres → acuse por correo (Discord dio 401); falta la captura del mensaje de Discord

## Fase 17: Armado del documento final y control de calidad

### Estructura obligatoria

- [ ] **Portada**: logo institucional o empresarial, nombre del proyecto, integrantes, fecha de entrega → logo y nombre del proyecto listos; faltan integrantes, empresa, escuela y fecha en `preambulo.tex`
- [ ] **Índice** con numeración jerárquica (1., 1.1, 1.1.1) y paginación exacta → lo genera LaTeX
- [ ] **Introducción técnica**: los criterios técnicos que va a aplicar tu empresa de servicios → cap. 1
- [ ] Desarrollo de los **20 puntos**, cada uno con sus ítems pedidos → faltan los puntos 2, 4, 5, 6, 7, 13 y 14, y pasar el 8 y el 9 al informe
- [ ] **Conclusión final** (coherente, clara y con un resumen de los puntos relevantes) → cap. 14
- [ ] **Glosario** de todos los términos técnicos del proyecto (punto 19) → cap. 15
- [ ] **Bibliografía** en **normas APA 7.ª edición** (punto 20) → biblatex-apa (`referencias.bib`)
- [ ] **Anexos**: fotos, datos, croquis, capturas y material complementario, más el **Anexo A** de planificación → hay planos, scripts y lista de archivos entregados; falta el Anexo A

### Control de calidad

- [ ] Citas y referencias de todas las fuentes consultadas
- [ ] Redacción clara y comprensible
- [ ] Revisión ortográfica completa
- [ ] Verificar que cada punto tenga **todos** sus ítems
- [ ] Revisar que el formato sea uniforme en todo el documento
- [ ] Exportar a **PDF** → el informe compila sin errores ni referencias rotas (26/11, 142 págs.): borrador en `Informe_Final_FIRULAIS_borrador.pdf` y zip para Overleaf actualizado; falta la versión final con portada y capturas
- [ ] Revisar el PDF (paginación del índice, imágenes legibles, links)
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
